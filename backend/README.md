# Rotas — backend

API do app Rotas (FastAPI + Postgres/PostGIS), conforme o documento de projeto (§7 a §14).
Etapa 1 concluída: banco, rotas, paradas, geocodificação CNEFE + HERE, otimização em segundo plano.

## Como rodar

Pré-requisitos: Docker e [uv](https://docs.astral.sh/uv/). Dados pesados ficam em `~/rotas-data` (fora do projeto).

```bash
cd backend

# 1. Mapa da região (uma vez): Sul do Brasil recortado em São Leopoldo + Grande POA
./scripts/prepare_osm.sh

# 2. Banco, Valhalla e VROOM
docker compose up -d
./scripts/tune_valhalla.sh            # uma vez, depois do primeiro start do Valhalla

# 3. Configuração: copie e preencha a chave da HERE
cp .env.example .env

# 4. Tabelas e base de endereços (uma vez)
uv sync
PYTHONPATH=. uv run alembic upgrade head
PYTHONPATH=. uv run python scripts/load_cnefe.py --region grande-poa   # 31 cidades, ~2 mi endereços, ~2 min

# 5. API e worker (dois terminais)
PYTHONPATH=. uv run uvicorn app.main:app --host 0.0.0.0 --port 8000
PYTHONPATH=. uv run python -m app.worker
```

O Postgres usa a porta **5440** (5432–5435 já são usadas por outros projetos nesta máquina) e no máximo 512 MB de memória.

Os containers **não ligam sozinhos** com o Docker (economia de memória). Para ligar e desligar:

```bash
docker compose up -d     # liga banco, Valhalla, VROOM e MinIO (~900 MB)
docker compose stop      # desliga e libera a memória; os dados ficam
```

O worker reconecta sozinho se o banco reiniciar.

Fotos de comprovante: MinIO local nas portas **9010** (API) e **9011** (console; 9000–9001 já são usadas por outro projeto). O bucket é criado no primeiro envio. Em produção, Cloudflare R2: muda só `STORAGE_*` no `.env`. No celular por cabo, além da porta 8000, rode `adb reverse tcp:9010 tcp:9010`.

## API v1 (doc §14)

Login (doc §16): o app manda `Authorization: Bearer <token do Firebase>`; no primeiro acesso o usuário é criado com o idioma (`Accept-Language`) e o país (`X-Country`) do celular. Com `AUTH_MODE=dev` (só local e testes) todas as chamadas são do usuário de teste `dev` (o cabeçalho `X-Dev-User` troca o usuário).

Configuração do Firebase: `FIREBASE_PROJECT_ID` no `.env` e a chave de serviço em `.secrets/firebase-admin.json` (fora do git; usada para excluir contas).

| Método | Endpoint | O que faz |
| --- | --- | --- |
| GET / PATCH | `/v1/me` | Conta e preferências: idioma, unidade, app de navegação, tempo em cada parada (RF-02, RF-05) |
| GET | `/v1/me/export` | Exportar dados em JSON (RF-04) |
| DELETE | `/v1/me` | Excluir conta: apaga rotas e paradas, anonimiza o registro, remove do Firebase (RF-03) |
| GET | `/v1/geocode/suggest?q=&lon=&lat=` | Autocompletar (RF-11): base local (CNEFE) primeiro; HERE só se não achar, com 4+ letras, até 100 por usuário/dia e dentro do teto diário |
| GET / POST | `/v1/routes` | Listar / criar rota (partida por coordenada ou endereço; chegada: nenhuma, voltar, endereço) |
| GET / PATCH / DELETE | `/v1/routes/{id}` | Ver (com paradas, trechos e não encaixadas) / editar / excluir |
| POST | `/v1/routes/{id}/duplicate` | Duplicar (RF-10) |
| POST | `/v1/routes/{id}/stops` | Colar paradas. Até 50: na hora (200). Acima: job (202). Agrupa endereços repetidos (RF-18) |
| PATCH / DELETE | `/v1/stops/{id}` | Editar (endereço, complementos, janela, tempo de serviço, prioridade, pacotes, mover pino) / excluir |
| POST | `/v1/stops/{id}/ungroup` | Separar parada agrupada (RF-18) |
| PUT | `/v1/routes/{id}/order` | Reordenar à mão, sem reotimizar (RF-34) |
| POST | `/v1/routes/{id}/optimize` | Otimizar (`full` ou `remaining` a partir de `from`); responde 202 com o job |
| GET | `/v1/jobs/{id}` · POST `/v1/jobs/{id}/cancel` | Acompanhar / cancelar job |
| POST | `/v1/routes/{id}/start` · `/finish` | Iniciar (RF-40) / encerrar antes do fim (RF-46). A rota também encerra sozinha na última parada |
| POST | `/v1/stops/{id}/complete` | Entregue, não entregue (com motivo), pulada; `pending` desfaz (RF-42) |
| POST | `/v1/stops/{id}/photo-url` | URL pré-assinada para o app enviar a foto direto ao armazenamento (RF-43) |
| POST | `/v1/sync` | Lote do que foi feito sem sinal: `route.start`, `stop.complete`, `route.finish`. Vale a mudança mais recente pelo relógio do celular; a mais antiga volta `stale` (RF-45) |

Erros no formato `{"error": {"code", "message", "details"}}`, com os códigos do catálogo do doc.

## Planos (doc §17, RF-17, RF-35)

Regras só em `app/core/plans.py`:

| | Grátis | Pro (`users.pro_until` no futuro) |
| --- | --- | --- |
| Paradas por rota (depois de agrupar) | 15 (`country_config.free_max_stops`) | 250 |
| Otimizações por dia (fuso da rota) | 1 | 100, só contra abuso [calibrar] |
| Passou do limite | 402 `plan_limit_stops` / `plan_limit_optimizations` (o app abre o paywall) | 413 `route_too_large` |

- O limite de paradas é conferido **antes** de localizar os endereços: nada de consulta paga para paradas que não cabem.
- Otimização cancelada ou que falhou de vez volta para o saldo do dia. Reordenar à mão não conta.
- Execução da rota (iniciar, entregar, sincronizar) nunca é limitada.
- `GET /v1/me` traz `plan` (Pro, limite de paradas, otimizações usadas hoje) para o app mostrar "12 de 15 paradas".
- Assinatura (RevenueCat): `POST /v1/webhooks/revenuecat` recebe os avisos da loja (autenticado pelo cabeçalho `Authorization` configurado no painel, `REVENUECAT_WEBHOOK_AUTH`). Cada aviso é guardado em `billing_events` (o mesmo id, uma vez só) e o estado do assinante é consultado na API do RevenueCat (`REVENUECAT_API_KEY`, chave secreta) para gravar `pro_until` e `pro_status`. RevenueCat fora do ar: 503, e ele reenvia.
- `POST /v1/billing/refresh`: o app pede a atualização logo depois de comprar ou restaurar, sem esperar o aviso.
- Desenvolvimento, sem a loja ligada: `PYTHONPATH=. uv run python scripts/dev_pro.py` deixa as contas do banco local Pro (`--off` volta ao grátis).

## Geocodificação (doc §12)

Cadeia: **CNEFE (grátis) → cache → HERE (paga) → conferência**.

- CNEFE: número exato, interpolação, vizinho, rua; ruas homônimas desempatadas pelo bairro.
- HERE só entra quando o CNEFE não tem confiança ≥ 0,7. Resultados ficam 30 dias no cache (inclusive "não encontrado").
- Bairro digitado diferente do encontrado → conferência (`district_mismatch`).
- Pino movido pelo usuário vira referência permanente (RF-22).
- Teto diário de consultas pagas (`HERE_MAX_CALLS_PER_DAY`), contado em `geocode_log`. Se não couber, nada é chamado.

## Testes

```bash
PYTHONPATH=. uv run pytest -m "not slow"   # banco de teste rotas_test, HERE falsa
PYTHONPATH=. uv run pytest                 # inclui Valhalla, VROOM e MinIO reais
uv run ruff check . && uv run ruff format --check .
```

Os testes recriam o banco `rotas_test` a cada execução e nunca usam a chave da HERE.

## Medição de geocodificação

```bash
# simulação (mostra quantas consultas pagas gastaria) e depois --run
PYTHONPATH=. uv run python scripts/eval_geocoding.py ~/rotas-data/eval/macapa.csv \
    --center=-51.07,0.04 --city-hint "Macapá - AP" --chain here
```

Resultados de 25/11/2026 (50 endereços do Censo por cidade, só HERE):

| | São Leopoldo | Macapá |
| --- | --- | --- |
| Na porta (≤ 50 m) | 86% | 70% |
| Errado sem aviso, sem a regra do bairro | 4% | 12% |
| Errado sem aviso, com a regra do bairro | 4% | 4% |
| Marcados para conferir, com a regra | 14% | 38% |

## Diferenças em relação ao documento (registradas como ADRs 015 a 023, doc v1.7)

| Onde | Diferença | Motivo |
| --- | --- | --- |
| `addresses.street_type` | Tipo do logradouro em coluna própria | Achar "Passagem Paraíba" quando a base tem "Avenida Paraíba" |
| `geocode_cache.location` | Aceita NULL | Guardar "não encontrado" e não pagar de novo |
| `geocode_cache` | Colunas `label`, `district`, `result_type` | Mostrar e conferir sem nova consulta |
| `stops.created_at` | Coluna nova (migração 0002) | Ordem estável das paradas antes de otimizar |
| `stops.geocode_label`, `stops.district` | Colunas novas (migração 0003) | Mostrar "Rua X, 123 · Bairro" na lista, como nos mockups |
| `street_index` (view materializada), `usage_daily.suggestions_paid` | Migrações 0004 e 0005 | Autocompletar rápido (44 mil ruas em vez de 2 milhões de endereços) e limite diário de sugestões pagas por usuário |
| `stops.proof_note` (migração 0006), `prefs.proof_on_delivery` | Observação do comprovante em coluna própria; ajuste "Comprovante na entrega" | Não apagar o recado do cliente; quem não precisa de foto marca "Entregue" direto |
| `pick` em `POST /stops` | Parada escolhida no autocompletar entra já localizada | Não pagar a HERE de novo pela mesma parada |
| `app/models.py` | Um arquivo de modelos em vez de um por módulo | Evita importações circulares; o resto segue a estrutura do §10 |
| Testes | Banco `rotas_test` no Postgres do compose, em vez de testcontainers | Menos memória nesta máquina |
| País e fuso | Fixos (`BR`, `America/Sao_Paulo`) | Detecção pelo polígono do país (`country_boundaries`) fica para depois |

## Fora da etapa 1

Paywall e compra pela loja no app (etapa 5), outros países (Overture), servidor de produção.
