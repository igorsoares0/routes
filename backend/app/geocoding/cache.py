"""Cache de geocodificação no Postgres (tabela geocode_cache, doc §11 e §12).

Regras (doc §12, com uma diferença registrada na migração 0001):
- CNEFE e pino movido pelo usuário: permanente (expires_at NULL).
- HERE: 30 dias.
- Diferença: "não encontrado" e confiança baixa da HERE também ficam guardados (30 dias),
  para não pagar de novo pela mesma consulta.
- user_pin nunca é sobrescrito por outra fonte.
"""

from dataclasses import dataclass
from datetime import timedelta

from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.geocoding.types import GeocodeResult

HERE_TTL = timedelta(days=30)


@dataclass(frozen=True)
class CacheEntry:
    result: GeocodeResult | None  # None = "não encontrado" guardado


class PgGeocodeCache:
    def __init__(self, sm: async_sessionmaker[AsyncSession]) -> None:
        self._sm = sm

    async def get_many(self, country: str, keys: list[str]) -> dict[str, CacheEntry]:
        if not keys:
            return {}
        async with self._sm() as s:
            rows = await s.execute(
                text(
                    """
                    UPDATE geocode_cache SET hits = hits + 1
                    WHERE country = :country AND normalized_address = ANY(:keys)
                      AND (expires_at IS NULL OR expires_at > now())
                    RETURNING normalized_address, ST_X(location::geometry) AS lon,
                              ST_Y(location::geometry) AS lat, source, confidence, label,
                              district, result_type
                    """
                ),
                {"country": country, "keys": keys},
            )
            await s.commit()
        out = {}
        for r in rows.mappings():
            result = None
            if r["lon"] is not None:
                result = GeocodeResult(
                    lon=r["lon"],
                    lat=r["lat"],
                    label=r["label"] or "",
                    district=r["district"],
                    confidence=r["confidence"] or 0.0,
                    source=f"cache:{r['source']}",
                    result_type=r["result_type"] or "unknown",
                )
            out[r["normalized_address"]] = CacheEntry(result)
        return out

    async def put(
        self,
        country: str,
        key: str,
        result: GeocodeResult | None,
        source: str,
        ttl: timedelta | None = HERE_TTL,
    ) -> None:
        async with self._sm() as s:
            await s.execute(
                text(
                    """
                    INSERT INTO geocode_cache (country, normalized_address, location, source,
                        confidence, expires_at, label, district, result_type)
                    VALUES (:country, :key,
                        CASE WHEN CAST(:lon AS float8) IS NULL THEN NULL ELSE
                          ST_SetSRID(ST_MakePoint(:lon, :lat), 4326)::geography END,
                        :source, :conf,
                        CASE WHEN CAST(:ttl_s AS int) IS NULL THEN NULL
                             ELSE now() + make_interval(secs => :ttl_s) END,
                        :label, :district, :rtype)
                    ON CONFLICT (country, normalized_address) DO UPDATE SET
                        location = EXCLUDED.location, source = EXCLUDED.source,
                        confidence = EXCLUDED.confidence, expires_at = EXCLUDED.expires_at,
                        label = EXCLUDED.label, district = EXCLUDED.district,
                        result_type = EXCLUDED.result_type, updated_at = now()
                    WHERE geocode_cache.source <> 'user_pin' OR EXCLUDED.source = 'user_pin'
                    """
                ),
                {
                    "country": country,
                    "key": key,
                    "lon": result.lon if result else None,
                    "lat": result.lat if result else None,
                    "source": source,
                    "conf": result.confidence if result else None,
                    "ttl_s": int(ttl.total_seconds()) if ttl else None,
                    "label": result.label if result else None,
                    "district": result.district if result else None,
                    "rtype": result.result_type if result else None,
                },
            )
            await s.commit()
