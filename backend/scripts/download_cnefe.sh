#!/usr/bin/env bash
# Baixa o CNEFE 2022 (IBGE) de um município. Ex.:
#   scripts/download_cnefe.sh 43_RS 4318705_SAO_LEOPOLDO
#   scripts/download_cnefe.sh 16_AP 1600303_MACAPA
# O nome do arquivo está em https://ftp.ibge.gov.br/Cadastro_Nacional_de_Enderecos_para_Fins_Estatisticos/Censo_Demografico_2022/Arquivos_CNEFE/CSV/Municipio/
set -euo pipefail
UF_DIR="$1"; NAME="$2"
DEST="${ROTAS_DATA:-$HOME/rotas-data}/cnefe"
BASE="https://ftp.ibge.gov.br/Cadastro_Nacional_de_Enderecos_para_Fins_Estatisticos/Censo_Demografico_2022/Arquivos_CNEFE/CSV/Municipio"
mkdir -p "$DEST"
curl -sSL -o "$DEST/$NAME.zip" "$BASE/$UF_DIR/$NAME.zip"
python3 -I -c "import zipfile,sys; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])" "$DEST/$NAME.zip" "$DEST"
ls -lh "$DEST/$NAME.csv"
