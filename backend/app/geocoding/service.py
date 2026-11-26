"""Cadeia de geocodificação (doc §12): normalização → CNEFE (grátis) → cache → HERE → revisão.

- CNEFE resolve com confiança ≥ limiar: pronto, custo zero.
- Senão, a HERE entra (do cache, se já foi paga; senão paga, dentro do teto diário).
- Fica o resultado de maior confiança entre CNEFE e HERE.
- Bairro digitado diferente do bairro encontrado → conferência (rua homônima em outro bairro).
"""

import asyncio
import math
from dataclasses import dataclass

from rapidfuzz import fuzz

from app.geocoding.budget import PgCallBudget
from app.geocoding.cache import PgGeocodeCache
from app.geocoding.local_cnefe import CnefeGeocoder
from app.geocoding.normalize import cache_key, normalize
from app.geocoding.parse_br import fold, parse
from app.geocoding.types import Geocoder, GeocodeResult


@dataclass
class GeocodeUsage:
    """Contagem de uma requisição: o que foi pago, o que veio do cache e o que foi grátis."""

    paid_calls: int = 0
    cache_hits: int = 0
    local_hits: int = 0  # resolvidos pelo CNEFE, sem custo


@dataclass(frozen=True)
class GeoContext:
    """Onde a rota acontece: completa endereços sem cidade e orienta a busca."""

    city_hint: str  # "São Leopoldo, RS"
    center_lon: float
    center_lat: float
    country: str = "BR"


@dataclass(frozen=True)
class GeocodedStop:
    input_index: int
    raw_address: str
    query: str
    address_key: str
    complement: str | None
    result: GeocodeResult | None
    review_reasons: tuple[str, ...]

    @property
    def needs_review(self) -> bool:
        return bool(self.review_reasons)


@dataclass(frozen=True)
class ReviewPolicy:
    min_confidence: float
    max_distance_m: float


class GeocodingService:
    def __init__(
        self,
        geocoder: Geocoder,
        cache: PgGeocodeCache,
        budget: PgCallBudget,
        policy: ReviewPolicy,
        max_concurrency: int,
        local: CnefeGeocoder | None = None,
    ) -> None:
        self._geocoder = geocoder
        self._local = local
        self._cache = cache
        self._budget = budget
        self._policy = policy
        self._sem = asyncio.Semaphore(max_concurrency)

    @property
    def local(self) -> CnefeGeocoder | None:
        return self._local

    async def geocode_many(
        self, raw_addresses: list[str], usage: GeocodeUsage, ctx: GeoContext
    ) -> list[GeocodedStop]:
        # Mesma consulta aparece várias vezes (pacotes no mesmo endereço): geocodifica uma vez.
        normalized = [normalize(raw, ctx.city_hint) for raw in raw_addresses]
        unique = {cache_key(n.query): n.query for n in normalized}
        results = await self._resolve(unique, usage, ctx)

        stops = []
        for i, (raw, norm) in enumerate(zip(raw_addresses, normalized, strict=True)):
            key = cache_key(norm.query)
            result = results[key]
            stops.append(
                GeocodedStop(
                    input_index=i,
                    raw_address=raw,
                    query=norm.query,
                    address_key=key,
                    complement=norm.complement,
                    result=result,
                    review_reasons=review_reasons(result, self._policy, ctx, norm.query),
                )
            )
        return stops

    async def geocode_address(
        self, address: str, usage: GeocodeUsage, ctx: GeoContext
    ) -> GeocodeResult | None:
        norm = normalize(address, ctx.city_hint)
        key = cache_key(norm.query)
        return (await self._resolve({key: norm.query}, usage, ctx))[key]

    async def remember_pin(self, ctx: GeoContext, address: str, lon: float, lat: float) -> None:
        """RF-22: pino movido pelo usuário vira referência permanente para aquele endereço."""
        key = cache_key(normalize(address, ctx.city_hint).query)
        pin = GeocodeResult(lon, lat, label="", district=None, confidence=1.0,
                            source="user_pin", result_type="user_pin")  # fmt: skip
        await self._cache.put(ctx.country, key, pin, source="user_pin", ttl=None)

    async def _resolve(
        self, queries: dict[str, str], usage: GeocodeUsage, ctx: GeoContext
    ) -> dict[str, GeocodeResult | None]:
        """CNEFE primeiro; o resto vem do cache ou da HERE (dentro do teto; tudo ou nada)."""
        local: dict[str, GeocodeResult | None] = {}
        if self._local:
            for k, q in queries.items():
                local[k] = await self._local.geocode(q)
        good = {k: r for k, r in local.items() if r and r.confidence >= self._policy.min_confidence}
        usage.local_hits += len(good)
        await self._budget.log_free(ctx.country, "cnefe", [r.confidence for r in good.values()])

        pending = {k: q for k, q in queries.items() if k not in good}
        cached = await self._cache.get_many(ctx.country, list(pending))
        # Pino do usuário vale mais que qualquer base (RF-22)
        for k, entry in cached.items():
            if entry.result and entry.result.source == "cache:user_pin":
                good[k] = entry.result
        misses = {k: q for k, q in pending.items() if k not in cached}
        await self._budget.reserve(ctx.country, len(misses))
        usage.cache_hits += len(cached)
        usage.paid_calls += len(misses)

        async def call(key: str, query: str) -> tuple[str, GeocodeResult | None]:
            async with self._sem:
                result = await self._geocoder.geocode(query, (ctx.center_lon, ctx.center_lat))
            await self._cache.put(ctx.country, key, result, source="here")
            return key, result

        fetched = dict(await asyncio.gather(*(call(k, q) for k, q in misses.items())))
        paid = {k: e.result for k, e in cached.items()} | fetched
        return {k: good.get(k) or _best(local.get(k), paid.get(k)) for k in queries}


def _best(a: GeocodeResult | None, b: GeocodeResult | None) -> GeocodeResult | None:
    if a is None or b is None:
        return a or b
    return a if a.confidence >= b.confidence else b


def review_reasons(
    result: GeocodeResult | None, policy: ReviewPolicy, ctx: GeoContext, query: str | None = None
) -> tuple[str, ...]:
    if result is None:
        return ("not_found",)
    if result.result_type == "user_pin":
        return ()
    reasons = []
    if result.confidence < policy.min_confidence:
        reasons.append("low_confidence")
    if result.result_type in ("street", "locality", "postalCodePoint", "administrativeArea"):
        reasons.append("no_house_number")
    if query and district_mismatch(query, result, ctx.city_hint.split(",")[0]):
        reasons.append("district_mismatch")
    if haversine_m(ctx.center_lon, ctx.center_lat, result.lon, result.lat) > policy.max_distance_m:
        reasons.append("far_from_city")
    return tuple(reasons)


def haversine_m(lon1: float, lat1: float, lon2: float, lat2: float) -> float:
    r = 6_371_000
    p1, p2 = math.radians(lat1), math.radians(lat2)
    dp, dl = p2 - p1, math.radians(lon2 - lon1)
    a = math.sin(dp / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ** 2
    return 2 * r * math.asin(math.sqrt(a))


def district_mismatch(query: str, result: GeocodeResult, city: str | None = None) -> bool:
    """Bairro digitado não bate com o encontrado: sinal de rua homônima em outro bairro.

    Comparação tolerante ("Bairro Cristo Rei" = "Cristo Rei"; "Cidade de Macapa" ~ "Cidade
    de Macapá"). Sem bairro digitado ou sem bairro no resultado, não há o que comparar.
    """
    addr = parse(query, city)
    if not addr or not addr.district or not result.district:
        return False
    a = fold(addr.district).removeprefix("bairro ")
    b = fold(result.district).removeprefix("bairro ")
    return fuzz.token_set_ratio(a, b) < 80
