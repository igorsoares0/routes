"""Sorteia endereços da Overture Maps (tema addresses) para servir de gabarito.

Nos EUA, a Overture reúne bases públicas de endereço com coordenada por imóvel.

Uso (precisa de duckdb, que não é dependência do projeto):
    uv run --with duckdb python scripts/sample_overture.py \
        --bbox -97.85,30.20,-97.65,30.40 --country US --city Austin --state TX \
        -n 50 -o ~/rotas-data/eval/austin.csv

Saída no mesmo formato de sample_cnefe.py: id, group, query, lon, lat.
O texto imita uma lista de entrega: "1234 Main St, Austin, TX" (sem ZIP, como no Brasil sem CEP).
"""

import argparse
import csv
from pathlib import Path

import duckdb

RELEASE = "2026-11-18.0"


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--bbox", required=True, help="lon_min,lat_min,lon_max,lat_max")
    ap.add_argument("--country", required=True)
    ap.add_argument("--city", required=True)
    ap.add_argument("--state", required=True)
    ap.add_argument("-n", type=int, default=50)
    ap.add_argument("--seed", type=int, default=2026)
    ap.add_argument("--release", default=RELEASE)
    ap.add_argument("-o", "--out", required=True)
    args = ap.parse_args()
    x0, y0, x1, y1 = (float(v) for v in args.bbox.split(","))

    con = duckdb.connect()
    con.sql(
        "INSTALL httpfs; LOAD httpfs; INSTALL spatial; LOAD spatial; SET s3_region='us-west-2';"
    )
    rows = con.sql(
        f"""
        SELECT id, number, unit, street, ST_X(geometry) AS lon, ST_Y(geometry) AS lat
        FROM read_parquet(
            's3://overturemaps-us-west-2/release/{args.release}/theme=addresses/type=address/*',
            hive_partitioning=1)
        WHERE country = '{args.country}'
          AND bbox.xmin BETWEEN {x0} AND {x1} AND bbox.ymin BETWEEN {y0} AND {y1}
          AND number IS NOT NULL AND street IS NOT NULL
        USING SAMPLE reservoir({args.n * 4} ROWS) REPEATABLE ({args.seed})
        """
    ).fetchall()

    seen: set[tuple] = set()
    out = Path(args.out).expanduser()
    out.parent.mkdir(parents=True, exist_ok=True)
    written = 0
    with open(out, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["id", "group", "query", "lon", "lat"])
        for oid, number, _unit, street, lon, lat in rows:
            key = (number, street.lower())
            if key in seen:
                continue
            seen.add(key)
            w.writerow(
                [oid, "com_numero", f"{number} {street}, {args.city}, {args.state}", lon, lat]
            )
            written += 1
            if written == args.n:
                break
    print(f"{len(rows)} lidos; {written} sorteados → {out}")


if __name__ == "__main__":
    main()
