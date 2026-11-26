#!/usr/bin/env bash
# Ajusta o valhalla.json gerado no primeiro `docker compose up -d` e reinicia o serviço.
#
# - Limites para rotas de até 250 paradas (+ partida):
#     /route com até 300 pontos (padrão: 20); matriz de até 300x300 (padrão: 50x50).
# - Matriz com timedistancematrix: a API pede uma linha (1:N) por origem, em paralelo.
#   Com CostMatrix (padrão), 250 paradas levavam 45 s e ~11% dos pares voltavam "sem caminho"
#   quando a parada caía em via de acesso só para destino. Com isto: 12 s e nenhum par perdido.
# - allow_second_pass: se algum dia voltar para CostMatrix, refaz os pares que falharam
#   relaxando a restrição de "só destino".
set -euo pipefail
cd "$(dirname "$0")/.."
docker compose exec -T valhalla sh -c '
  jq ".service_limits.auto.max_locations = 300
      | .service_limits.auto.max_matrix_location_pairs = 90000
      | .thor.source_to_target_algorithm = \"timedistancematrix\"
      | .thor.costmatrix.allow_second_pass = true" \
    /custom_files/valhalla.json > /tmp/v.json && cp /tmp/v.json /custom_files/valhalla.json'
docker compose restart valhalla
echo "Valhalla ajustado."
