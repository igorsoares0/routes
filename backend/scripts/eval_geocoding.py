"""Mede a qualidade da geocodificação contra um gabarito (doc §12; arquivo previsto no §10).

Cada linha do gabarito tem o texto do endereço e a coordenada certa (CNEFE, Overture).
O script passa o texto pela mesma cadeia da API (normalização → cache → HERE) e mede
a distância até a coordenada certa.

Uso (a partir de backend/):
    # 1) simulação: mostra quantas consultas PAGAS a avaliação vai gastar, sem gastar nada
    PYTHONPATH=. uv run python scripts/eval_geocoding.py ~/rotas-data/eval/macapa.csv \
        --center -51.07,0.04 --city-hint "Macapá - AP"
    # 2) para valer
    uv run python scripts/eval_geocoding.py ... --run

Consultas já feitas ficam no cache: rodar de novo não custa nada.
As chamadas pagas contam no mesmo teto diário da API (HERE_MAX_CALLS_PER_DAY).
"""

import argparse
import asyncio
import csv
import statistics
from collections import Counter
from pathlib import Path

import httpx

from app.config import get_settings
from app.db import sessionmaker
from app.geocoding.budget import PgCallBudget
from app.geocoding.cache import PgGeocodeCache
from app.geocoding.local_cnefe import CnefeGeocoder
from app.geocoding.normalize import cache_key, normalize
from app.geocoding.providers.here import HereGeocoder
from app.geocoding.service import (
    GeocodeUsage,
    GeocodingService,
    GeoContext,
    ReviewPolicy,
    haversine_m,
)

# Faixas de erro [calibrar]. Na numeração brasileira, 1 número ≈ 1 metro de rua.
DOOR_M = 50  # na porta ou no vizinho: o motorista acha sem esforço
BLOCK_M = 150  # na quadra certa: acha olhando


def bucket(err: float | None) -> str:
    if err is None:
        return "nao_encontrado"
    if err <= DOOR_M:
        return "porta"
    if err <= BLOCK_M:
        return "quadra"
    return "errado"


async def run(args: argparse.Namespace, rows: list[dict]) -> list[dict] | None:
    cfg = get_settings()
    lon0, lat0 = (float(v) for v in args.center.split(","))
    ctx = GeoContext(args.city_hint, lon0, lat0, args.country[:2])
    sm = sessionmaker()
    budget = PgCallBudget(sm, cfg.here_max_calls_per_day)
    local = CnefeGeocoder(sm) if args.chain == "cnefe+here" else None

    # Simulação: quantas consultas iriam para a HERE (sem CNEFE confiante e fora do cache)
    queries = {
        cache_key(normalize(r["query"], args.city_hint).query): normalize(
            r["query"], args.city_hint
        ).query
        for r in rows
    }
    need = {}
    for k, q in queries.items():
        if local:
            r = await local.geocode(q)
            if r and r.confidence >= cfg.review_confidence:
                continue
        need[k] = q
    cached = await PgGeocodeCache(sm).get_many(ctx.country, list(need))
    to_pay = len(need) - len(cached)
    print(f"{len(rows)} endereços ({args.chain}); {to_pay} consultas pagas necessárias.")
    print(f"Hoje: {await budget.used_today()} de {budget.max_per_day} consultas pagas usadas.")
    if not args.run:
        print("Simulação. Nada foi consultado. Rode com --run para valer.")
        return None

    async with httpx.AsyncClient() as client:
        here = HereGeocoder(client, cfg.here_api_key, cfg.here_geocode_url,
                            lon0, lat0, args.country, args.lang)  # fmt: skip
        geo = GeocodingService(
            here,
            PgGeocodeCache(sm),
            budget,
            ReviewPolicy(cfg.review_confidence, cfg.max_distance_from_city_m),
            max_concurrency=cfg.here_max_concurrency,
            local=local,
        )
        usage = GeocodeUsage()
        stops = await geo.geocode_many([r["query"] for r in rows], usage, ctx)

    out_rows = []
    for r, s in zip(rows, stops, strict=True):
        res = s.result
        err = (
            None if res is None else haversine_m(float(r["lon"]), float(r["lat"]), res.lon, res.lat)
        )
        out_rows.append(
            {
                "group": r["group"],
                "query": r["query"],
                "found": res.label if res else "",
                "result_type": res.result_type if res else "",
                "confidence": f"{res.confidence:.2f}" if res else "",
                "error_m": "" if err is None else round(err),
                "bucket": bucket(err),
                "flagged_for_review": s.needs_review,
            }
        )

    print(
        f"\nPagas: {usage.paid_calls} · cache: {usage.cache_hits}"
        f" · CNEFE (grátis): {usage.local_hits}"
    )
    return out_rows


def report(out_rows: list[dict]) -> None:
    n = len(out_rows)
    b = Counter(r["bucket"] for r in out_rows)
    errs = [r["error_m"] for r in out_rows if r["error_m"] != ""]
    # O que importa para o motorista: erro grande que o app NÃO avisou.
    silent = sum(
        1
        for r in out_rows
        if r["bucket"] in ("errado", "nao_encontrado") and not r["flagged_for_review"]
    )
    flagged = sum(1 for r in out_rows if r["flagged_for_review"])
    print(f"Na porta (≤{DOOR_M} m):      {b['porta']:3d}  {b['porta'] / n:.0%}")
    print(f"Na quadra (≤{BLOCK_M} m):    {b['quadra']:3d}  {b['quadra'] / n:.0%}")
    print(f"Errado (>{BLOCK_M} m):       {b['errado']:3d}  {b['errado'] / n:.0%}")
    print(f"Não encontrado:        {b['nao_encontrado']:3d}  {b['nao_encontrado'] / n:.0%}")
    print(f"Erro mediano:          {statistics.median(errs):.0f} m" if errs else "")
    print(f"Marcados p/ conferir:  {flagged:3d}  {flagged / n:.0%}")
    print(f"Errados SEM aviso:     {silent:3d}  {silent / n:.0%}   ← o pior caso para o motorista")
    by_group = Counter(r["group"] for r in out_rows)
    for g, cnt in by_group.items():
        ok = sum(1 for r in out_rows if r["group"] == g and r["bucket"] == "porta")
        print(f"  {g}: {ok}/{cnt} na porta")


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("gold")
    ap.add_argument("--center", required=True, help="lon,lat do centro da cidade (viés)")
    ap.add_argument("--city-hint", required=True)
    ap.add_argument("--country", default="BRA")
    ap.add_argument("--lang", default="pt-BR")
    ap.add_argument(
        "--chain",
        choices=["here", "cnefe+here"],
        default="cnefe+here",
        help="'here' mede só a HERE. Atenção: com gabarito do próprio CNEFE, 'cnefe+here' "
        "acerta por construção — serve para medir custo, não qualidade.",
    )
    ap.add_argument("--run", action="store_true", help="consultar a HERE de verdade")
    args = ap.parse_args()
    gold = Path(args.gold).expanduser()
    with open(gold, encoding="utf-8") as f:
        rows = list(csv.DictReader(f))
    out_rows = asyncio.run(run(args, rows))
    if out_rows is None:
        return
    report(out_rows)
    out = gold.with_suffix(".result.csv")
    with open(out, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=list(out_rows[0]))
        w.writeheader()
        w.writerows(out_rows)
    print(f"Detalhe: {out}")


if __name__ == "__main__":
    main()
