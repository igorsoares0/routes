#!/usr/bin/env bash
# Prepara o mapa para o Valhalla local: baixa o Sul do Brasil (Geofabrik) e recorta
# a região de São Leopoldo + Vale dos Sinos + Grande Porto Alegre.
# Estratégia "simple": a "smart" estoura a memória com 4 GB de RAM.
#
# Uso: scripts/prepare_osm.sh            (dados em ~/rotas-data)
#      ROTAS_DATA=/outro/lugar scripts/prepare_osm.sh
set -euo pipefail

DATA="${ROTAS_DATA:-$HOME/rotas-data}"
# lon_min,lat_min,lon_max,lat_max
BBOX="${BBOX:--51.45,-30.25,-50.85,-29.45}"
SRC_URL="https://download.geofabrik.de/south-america/brazil/sul-latest.osm.pbf"

mkdir -p "$DATA/osm" "$DATA/valhalla"

if [[ ! -f "$DATA/osm/sul-latest.osm.pbf" ]]; then
  echo "Baixando $SRC_URL ..."
  curl -sSL -o "$DATA/osm/sul-latest.osm.pbf" "$SRC_URL"
fi

echo "Recortando bbox $BBOX ..."
docker run --rm -v "$DATA/osm:/data" iboates/osmium:latest \
  extract --bbox "$BBOX" --strategy simple --overwrite \
  -o /data/regiao-sao-leopoldo.osm.pbf /data/sul-latest.osm.pbf

cp "$DATA/osm/regiao-sao-leopoldo.osm.pbf" "$DATA/valhalla/"
ls -lh "$DATA/valhalla/"
echo "Pronto. Agora: docker compose up -d (o primeiro build dos tiles leva alguns minutos)."
