"""Carrega o CNEFE 2022 (IBGE) na tabela addresses (doc §10, §12).

Uso (a partir de backend/):
    PYTHONPATH=. uv run python scripts/load_cnefe.py --region grande-poa
    PYTHONPATH=. uv run python scripts/load_cnefe.py 1600303          # um município (Macapá)

- Baixa o CSV de cada município do FTP do IBGE para ~/rotas-data/cnefe (se ainda não estiver lá).
- Lê em fluxo e grava em lotes: usa pouca memória mesmo para Porto Alegre (~800 mil endereços).
- Recarregar um município apaga os endereços antigos dele antes (idempotente).
"""

import argparse
import asyncio
import csv
import io
import os
import re
import sys
import time
import urllib.parse
import urllib.request
import zipfile
from collections.abc import Iterator
from pathlib import Path

import asyncpg

from app.config import get_settings
from app.geocoding.parse_br import fold

BASE = (
    "https://ftp.ibge.gov.br/Cadastro_Nacional_de_Enderecos_para_Fins_Estatisticos/"
    "Censo_Demografico_2022/Arquivos_CNEFE/CSV/Municipio/"
)
UF_DIRS = {
    "11": "11_RO", "12": "12_AC", "13": "13_AM", "14": "14_RR", "15": "15_PA", "16": "16_AP",
    "17": "17_TO", "21": "21_MA", "22": "22_PI", "23": "23_CE", "24": "24_RN", "25": "25_PB",
    "26": "26_PE", "27": "27_AL", "28": "28_SE", "29": "29_BA", "31": "31_MG", "32": "32_ES",
    "33": "33_RJ", "35": "35_SP", "41": "41_PR", "42": "42_SC", "43": "43_RS", "50": "50_MS",
    "51": "51_MT", "52": "52_GO", "53": "53_DF",
}  # fmt: skip

# Grande Porto Alegre + Vale dos Sinos: a mesma área do mapa do Valhalla (prepare_osm.sh)
REGIONS = {
    "grande-poa": [
        "4300604", "4300877", "4302352", "4303103", "4303905", "4304606", "4304689", "4306403",
        "4306767", "4307609", "4307708", "4309050", "4309209", "4309308", "4310801", "4311627",
        "4312476", "4313060", "4313375", "4313409", "4314035", "4314803", "4314902", "4315149",
        "4316956", "4318481", "4318705", "4319505", "4319901", "4320008", "4323002",
    ],
}  # fmt: skip

DATA = Path(os.environ.get("ROTAS_DATA", "~/rotas-data")).expanduser() / "cnefe"
BATCH = 20_000


def find_file(code: str) -> str:
    """'4307609' → '4307609_ESTÂNCIA_VELHA' (o IBGE usa acento em alguns nomes)."""
    uf_dir = UF_DIRS[code[:2]]
    with urllib.request.urlopen(f"{BASE}{uf_dir}/", timeout=60) as resp:
        html = resp.read().decode("utf-8", "replace")
    for href in re.findall(r'href="([^"]+\.zip)"', html):
        name = urllib.parse.unquote(href)[:-4]
        if name.startswith(code + "_"):
            return name
    raise SystemExit(f"Município {code} não encontrado no FTP do IBGE")


def ensure_csv(code: str) -> Path:
    existing = sorted(DATA.glob(f"{code}_*.csv"))
    if existing:
        return existing[0]
    name = find_file(code)
    DATA.mkdir(parents=True, exist_ok=True)
    zip_path = DATA / f"{name}.zip"
    url = f"{BASE}{UF_DIRS[code[:2]]}/{urllib.parse.quote(name)}.zip"
    urllib.request.urlretrieve(url, zip_path)
    with zipfile.ZipFile(zip_path) as z:
        z.extractall(DATA)
    zip_path.unlink()
    return next(DATA.glob(f"{code}_*.csv"))


def city_name(csv_path: Path) -> str:
    return fold(csv_path.stem.split("_", 1)[1].replace("_", " "))


def rows(csv_path: Path, code: str, city: str) -> Iterator[tuple]:
    with open(csv_path, encoding="utf-8") as f:
        for r in csv.DictReader(f, delimiter=";"):
            if not r["LATITUDE"]:
                continue
            num = r["NUM_ENDERECO"]
            number_int = int(num) if num.isdigit() and num != "0" else None
            mod = r["DSC_MODIFICADOR"]
            number = None if number_int is None else (f"{num}{mod}" if len(mod) == 1 else num)
            street = " ".join(p for p in (r["NOM_TITULO_SEGLOGR"], r["NOM_SEGLOGR"]) if p)
            yield (
                r.get("CEP") or None,
                fold(r["NOM_TIPO_SEGLOGR"]) or None,
                fold(street),
                number,
                number_int,
                fold(r["DSC_LOCALIDADE"]) or None,
                city,
                code,
                float(r["LONGITUDE"]),
                float(r["LATITUDE"]),
                int(r["NV_GEO_COORD"]) if (r.get("NV_GEO_COORD") or "").isdigit() else None,
            )


def to_tsv(batch: list[tuple]) -> bytes:
    out = io.StringIO()
    w = csv.writer(out, delimiter="\t", lineterminator="\n")
    for row in batch:
        w.writerow(["\\N" if v is None else v for v in row])
    return out.getvalue().encode()


async def load(conn: asyncpg.Connection, code: str, csv_path: Path | None = None) -> int:
    csv_path = csv_path or ensure_csv(code)
    city = city_name(csv_path)
    uf = UF_DIRS[code[:2]][3:]
    async with conn.transaction():
        await conn.execute("DELETE FROM addresses WHERE country = 'BR' AND city_code = $1", code)
        await conn.execute(
            """INSERT INTO municipalities (code, name_norm, uf) VALUES ($1, $2, $3)
               ON CONFLICT (code) DO UPDATE SET name_norm = $2, uf = $3""",
            code, city, uf,
        )  # fmt: skip
        await conn.execute(
            """CREATE TEMP TABLE IF NOT EXISTS staging (
                 postcode TEXT, street_type TEXT, street_norm TEXT, number TEXT, number_int INT,
                 neighborhood TEXT, city TEXT, city_code TEXT, lon FLOAT8, lat FLOAT8,
                 quality SMALLINT) ON COMMIT DELETE ROWS"""
        )
        total, batch = 0, []
        for row in rows(csv_path, code, city):
            batch.append(row)
            if len(batch) >= BATCH:
                await conn.copy_to_table("staging", source=io.BytesIO(to_tsv(batch)))
                total += len(batch)
                batch = []
        if batch:
            await conn.copy_to_table("staging", source=io.BytesIO(to_tsv(batch)))
            total += len(batch)
        await conn.execute(
            """INSERT INTO addresses (country, postcode, street_type, street_norm, number,
                 number_int, neighborhood, city, city_code, location, source, quality)
               SELECT 'BR', postcode, street_type, street_norm, number, number_int,
                 neighborhood, city, city_code,
                 ST_SetSRID(ST_MakePoint(lon, lat), 4326)::geography, 'cnefe', quality
               FROM staging"""
        )
    return total


async def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("codes", nargs="*", help="códigos IBGE de municípios")
    ap.add_argument("--region", choices=sorted(REGIONS))
    ap.add_argument("--database-url", default=get_settings().database_url)
    args = ap.parse_args()
    codes = list(args.codes) + (REGIONS[args.region] if args.region else [])
    if not codes:
        ap.error("informe códigos de município ou --region")

    dsn = args.database_url.replace("postgresql+asyncpg://", "postgresql://")
    conn = await asyncpg.connect(dsn)
    try:
        grand = 0
        for i, code in enumerate(codes, 1):
            t = time.time()
            n = await load(conn, code)
            grand += n
            print(
                f"[{i}/{len(codes)}] {code}: {n:,} endereços em {time.time() - t:.0f}s", flush=True
            )
        await conn.execute("ANALYZE addresses_br")
        # Índice de ruas do autocompletar (migração 0004)
        await conn.execute("REFRESH MATERIALIZED VIEW street_index")
        print(f"Total: {grand:,} endereços.")
    finally:
        await conn.close()


if __name__ == "__main__":
    sys.exit(asyncio.run(main()))
