"""HERE Geocoding & Search v7 (doc §12: provedor pago, fallback da cadeia).

Entra só quando o CNEFE não resolve com confiança (app/geocoding/service.py).
"""

import httpx

from app.core.errors import GeocoderUnavailable
from app.geocoding.types import GeocodeResult


class HereGeocoder:
    def __init__(
        self,
        client: httpx.AsyncClient,
        api_key: str,
        url: str,
        bias_lon: float = -51.1477,
        bias_lat: float = -29.7604,
        country: str = "BRA",
        lang: str = "pt-BR",
    ) -> None:
        self._client = client
        self._api_key = api_key
        self._url = url
        self._at = f"{bias_lat},{bias_lon}"  # HERE usa lat,lon
        self._country = country  # ISO 3166-1 alfa-3
        self._lang = lang

    async def geocode(
        self, query: str, near: tuple[float, float] | None = None
    ) -> GeocodeResult | None:
        if not self._api_key:
            raise GeocoderUnavailable("HERE_API_KEY is not set")
        params = {
            "q": query,
            "in": f"countryCode:{self._country}",
            "at": f"{near[1]},{near[0]}" if near else self._at,
            "lang": self._lang,
            "limit": "1",
            "apiKey": self._api_key,
        }
        try:
            resp = await self._client.get(self._url, params=params, timeout=10)
        except httpx.HTTPError as exc:
            raise GeocoderUnavailable(f"HERE request failed: {type(exc).__name__}") from exc
        if resp.status_code in (401, 403):
            raise GeocoderUnavailable("HERE rejected the API key")
        if resp.status_code == 429:
            raise GeocoderUnavailable("HERE rate limit")
        if resp.status_code >= 400:
            raise GeocoderUnavailable(f"HERE status {resp.status_code}")
        return parse_here_response(resp.json())


def parse_here_response(data: dict) -> GeocodeResult | None:
    items = data.get("items") or []
    if not items:
        return None
    item = items[0]
    # "access" é o ponto de chegada na rua (melhor para rotear); "position" é o centro do imóvel.
    access = item.get("access") or []
    pos = access[0] if access else item["position"]
    address = item.get("address", {})
    return GeocodeResult(
        lon=pos["lng"],
        lat=pos["lat"],
        label=_short_label(address) or item.get("title", ""),
        district=address.get("district"),
        confidence=float(item.get("scoring", {}).get("queryScore", 0.0)),
        source="here",
        result_type=item.get("resultType", "unknown"),
    )


def _short_label(address: dict) -> str:
    street = address.get("street")
    number = address.get("houseNumber")
    if street and number:
        return f"{street}, {number}"
    return street or address.get("label", "")
