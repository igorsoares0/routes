"""Só desenvolvimento: deixa as contas do banco local como Pro (ou volta ao grátis).

Enquanto a compra de verdade (RevenueCat) não está ligada, é assim que se testa o app sem
esbarrar nos limites do plano grátis. Recusa rodar fora de localhost.

    PYTHONPATH=. uv run python scripts/dev_pro.py            # Pro por 365 dias
    PYTHONPATH=. uv run python scripts/dev_pro.py --off      # volta ao grátis
"""

import argparse
import asyncio

import asyncpg

from app.config import get_settings


async def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--days", type=int, default=365)
    parser.add_argument("--off", action="store_true")
    args = parser.parse_args()

    url = get_settings().database_url.replace("+asyncpg", "")
    if "@localhost" not in url and "@127.0.0.1" not in url:
        raise SystemExit("recusado: só no banco local")
    conn = await asyncpg.connect(url)
    try:
        if args.off:
            done = await conn.execute(
                "UPDATE users SET pro_until = NULL, pro_status = NULL WHERE deleted_at IS NULL"
            )
        else:
            done = await conn.execute(
                """UPDATE users SET pro_until = now() + make_interval(days => $1),
                          pro_status = 'active'
                   WHERE deleted_at IS NULL""",
                args.days,
            )
    finally:
        await conn.close()
    print(f"{done.split()[-1]} conta(s): {'grátis' if args.off else f'Pro por {args.days} dias'}")


if __name__ == "__main__":
    asyncio.run(main())
