"""HERE Autosuggest: a camada paga do autocompletar (só quando a base local não acha nada).

Sempre chamada pelo backend: a chave da HERE nunca vai para o app.
"""

import httpx

from app.core.errors import GeocoderUnavailable
from app.geocoding.types import Suggestion


class HereSuggester:
    def __init__(self, client: httpx.AsyncClient, api_key: str, url: str) -> None:
        self._client = client
        self._api_key = api_key
        self._url = url

    async def suggest(
        self, query: str, near: tuple[float, float], country3: str | None, lang: str, limit: int
    ) -> list[Suggestion]:
        if not self._api_key:
            raise GeocoderUnavailable("HERE_API_KEY is not set")
        params = {
            "q": query,
            "at": f"{near[1]},{near[0]}",
            "lang": lang,
            "limit": str(limit),
            "apiKey": self._api_key,
        }
        if country3:
            params["in"] = f"countryCode:{country3}"
        try:
            resp = await self._client.get(self._url, params=params, timeout=8)
        except httpx.HTTPError as exc:
            raise GeocoderUnavailable(f"HERE autosuggest failed: {type(exc).__name__}") from exc
        if resp.status_code >= 400:
            raise GeocoderUnavailable(f"HERE autosuggest status {resp.status_code}")
        return parse_autosuggest(resp.json())


def parse_autosuggest(data: dict) -> list[Suggestion]:
    out = []
    for item in data.get("items", []):
        rtype = item.get("resultType")
        pos = item.get("position")
        if rtype not in ("houseNumber", "street", "place") or not pos:
            continue  # buscas por categoria, cidades etc. não servem para uma parada
        a = item.get("address", {})
        street, number = a.get("street"), a.get("houseNumber")
        if rtype == "street" and street:
            label, kind, status, text = street, "street", None, f"{street}, "
        elif rtype == "houseNumber" and street and number:
            label, kind = f"{street}, {number}", "address"
            status = "approx" if item.get("houseNumberType") == "interpolated" else "exact"
            text = a.get("label") or label
        else:
            label, kind, status = item.get("title", ""), "address", None
            text = a.get("label") or label
        out.append(
            Suggestion(
                label=label,
                district=a.get("district"),
                city=a.get("city"),
                lon=pos["lng"],
                lat=pos["lat"],
                kind=kind,
                number_status=status,
                source="here",
                text=text,
            )
        )
    return out
