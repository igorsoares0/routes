"""Sorteia endereços do CNEFE 2022 para servir de gabarito na avaliação de geocodificação.

Uso:
    uv run python scripts/sample_cnefe.py ~/rotas-data/cnefe/1600303_MACAPA.csv \
        --city "Macapá" --uf AP -n 50 -o ~/rotas-data/eval/macapa.csv

Saída (CSV): id, group, query, lon, lat
- Só casas (espécie 1) e comércios/serviços (espécie 6): o que recebe entrega.
- Só coordenada original do Censo (NV_GEO_COORD = 1), a mais confiável.
- Sem repetir o mesmo endereço (prédios aparecem uma vez por unidade).
- "Sem número" entra na proporção em que aparece na cidade (é a realidade da entrega).
- O texto imita uma lista de entrega: "Rua X, 123, Bairro, Cidade - UF", sem CEP.
"""

import argparse
import csv
import random
from pathlib import Path


def title(s: str) -> str:
    small = {"de", "da", "do", "das", "dos", "e"}
    words = s.lower().split()
    return " ".join(w if w in small and i else w.capitalize() for i, w in enumerate(words))


def to_query(r: dict, city: str, uf: str) -> tuple[str, str]:
    street = " ".join(
        p for p in (r["NOM_TIPO_SEGLOGR"], r["NOM_TITULO_SEGLOGR"], r["NOM_SEGLOGR"]) if p
    )
    num, mod = r["NUM_ENDERECO"], r["DSC_MODIFICADOR"]
    if num in ("", "0") or mod == "SN":
        number, group = "s/n", "sem_numero"
    else:
        letter = mod if len(mod) == 1 else ""  # 123-A
        number = f"{num}{('-' + letter) if letter else ''}"
        group = "numero_com_letra" if letter else "com_numero"
    bairro = r["DSC_LOCALIDADE"]
    parts = [title(street), number]
    if bairro and bairro.upper() != city.upper():
        parts.append(title(bairro))
    parts.append(f"{city} - {uf}")
    return ", ".join(parts), group


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("cnefe_csv")
    ap.add_argument("--city", required=True)
    ap.add_argument("--uf", required=True)
    ap.add_argument("-n", type=int, default=50)
    ap.add_argument("--seed", type=int, default=2026)
    ap.add_argument("-o", "--out", required=True)
    args = ap.parse_args()

    seen: set[tuple] = set()
    pool = []
    with open(args.cnefe_csv, encoding="utf-8") as f:
        for r in csv.DictReader(f, delimiter=";"):
            if r["NV_GEO_COORD"] != "1" or r["COD_ESPECIE"] not in ("1", "6"):
                continue
            key = (r["NOM_SEGLOGR"], r["NUM_ENDERECO"], r["DSC_MODIFICADOR"], r["DSC_LOCALIDADE"])
            if key in seen:
                continue
            seen.add(key)
            pool.append(r)

    random.Random(args.seed).shuffle(pool)
    Path(args.out).expanduser().parent.mkdir(parents=True, exist_ok=True)
    with open(Path(args.out).expanduser(), "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["id", "group", "query", "lon", "lat"])
        for r in pool[: args.n]:
            query, group = to_query(r, args.city, args.uf)
            w.writerow([r["COD_UNICO_ENDERECO"], group, query, r["LONGITUDE"], r["LATITUDE"]])
    n = min(args.n, len(pool))
    print(f"{len(pool)} endereços distintos no filtro; {n} sorteados → {args.out}")


if __name__ == "__main__":
    main()
