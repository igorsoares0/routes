"""Leva o cache em arquivo do protótipo (.cache/geocode.json) para o Postgres.

Também leva a contagem de consultas pagas (.cache/here_usage.json) para geocode_log, para o
teto diário continuar valendo. Rodar uma vez; rodar de novo não duplica o cache (só atualiza),
mas duplicaria a contagem — por isso a contagem só é levada se o dia ainda não tiver registros.

Uso (a partir de backend/):  PYTHONPATH=. uv run python scripts/migrate_file_cache.py
"""

import asyncio
import json
from datetime import UTC, datetime
from pathlib import Path

from sqlalchemy import text

from app.db import dispose, sessionmaker
from app.geocoding.cache import HERE_TTL, PgGeocodeCache
from app.geocoding.normalize import cache_key
from app.geocoding.types import GeocodeResult


async def main() -> None:
    sm = sessionmaker()
    cache = PgGeocodeCache(sm)
    path = Path(".cache/geocode.json")
    data = json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}
    moved = 0
    for key, entry in data.items():
        raw = entry["result"]
        result = GeocodeResult(**raw) if raw else None
        remaining = entry["expires_at"] - datetime.now(UTC).timestamp()
        if remaining <= 0:
            continue
        source = (result.source if result else "here").removeprefix("cache:")
        ttl = min(HERE_TTL, HERE_TTL * (remaining / HERE_TTL.total_seconds()))
        await cache.put("BR", cache_key(key), result, source=source, ttl=ttl)
        moved += 1
    print(f"Cache: {moved} de {len(data)} entradas levadas para o banco.")

    usage_path = Path(".cache/here_usage.json")
    usage = json.loads(usage_path.read_text()) if usage_path.exists() else {}
    async with sm() as s:
        for day, count in usage.items():
            exists = await s.execute(
                text("SELECT count(*) FROM geocode_log WHERE paid_call AND created_at::date = :d"),
                {"d": datetime.fromisoformat(day).date()},
            )
            if exists.scalar_one():
                print(f"Contagem de {day}: já existe no banco, mantida.")
                continue
            await s.execute(
                text(
                    """INSERT INTO geocode_log (country, source, paid_call, created_at)
                       SELECT 'BR', 'here', true, CAST(:d AS date) + time '12:00'
                       FROM generate_series(1, :n)"""
                ),
                {"d": datetime.fromisoformat(day).date(), "n": count},
            )
            print(f"Contagem de {day}: {count} consultas pagas levadas para o banco.")
        await s.commit()
    await dispose()


if __name__ == "__main__":
    asyncio.run(main())
