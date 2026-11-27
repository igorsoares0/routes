# Rotas: documento de projeto

Nov 24, 2026 · @igor

Nome provisório. Versão 1.7, 26/11/2026.

## Histórico de mudanças

| Versão | Mudança |
| --- | --- |
| 1.7 | Etapa 4, comprovante (ADR-023): observação do comprovante em coluna própria; ajuste "Comprovante na entrega". |
| 1.6 | Etapa 4, backend (ADR-022): desfazer parada, encerrar antes do fim, fim automático na última parada, conclusão inicia a rota; reotimizar no meio da rota mantém "em andamento". |
| 1.5 | Etapa 3 (ADR-021): autocompletar em três camadas (base local, HERE como reserva com limites, texto livre); índice de ruas; parada escolhida numa sugestão entra já localizada. |
| 1.4 | Etapa 2 do app (ADR-020): cada parada guarda o endereço como foi encontrado e o bairro. |
| 1.3 | Decisões da etapa 1 do backend (ADRs 015 a 019): tipo do logradouro separado na base de endereços; cache guarda também "não encontrado" da HERE; bairro diferente do digitado vai para conferência; ordem de criação das paradas; testes no Postgres do compose. |
| 1.2 | Lançamento global; Valhalla com o planeta no lugar de OSRM + roteamento hospedado; Overture para todos os países cobertos; app em português, inglês e espanhol; preço por país; GDPR junto com LGPD; gestão de frota removida do produto (registrada em `docs/ideias.md`). |
| 1.1 | Limite de 250 paradas; agrupamento de endereços repetidos; localização só com o app aberto; acompanhamento ao vivo e recálculo de desvio fora da versão 1. |
| 1.0 | Versão inicial. |

## 0. Como usar este documento

Este é o documento-mãe do projeto. Ele vale para pessoas e para agentes de código.

| Seções | Assunto |
| --- | --- |
| 1 a 6 | O produto: o que construir e para quem |
| 7 a 20 | A técnica: como construir |
| 21 a 27 | Privacidade, segurança, qualidade e operação |
| 28 e 29 | Organização do trabalho e o que ainda está em aberto |

**Regras**

- Quando este documento e o código divergirem, o documento vence até ser atualizado por uma decisão registrada (ADR).
- Requisitos têm identificadores (RF-xx, RNF-xx). Specs, testes e commits citam esses identificadores. Identificadores removidos não são reaproveitados.
- Itens marcados **\[calibrar\]** são estimativas que serão ajustadas depois dos spikes (seção 27).

## 1. Visão do produto

### Problema

Entregadores autônomos perdem tempo e combustível montando a ordem das entregas na mão. Os apps existentes funcionam, mas usam bases de endereço fracas em vários países, como o Brasil, e cobram preços pensados para poucos mercados.

### Proposta

Um app que transforma uma lista de endereços numa rota otimizada em segundos, acerta endereços melhor que os concorrentes onde há boas bases abertas, funciona sem sinal durante a rota e custa pouco.

### Público

Motorista, motoboy ou ciclista autônomo, de 20 a 200 paradas por dia, que trabalha para transportadoras, marketplaces ou por conta própria, em qualquer país.

### Lançamento

Disponível em todas as lojas, em todos os países, desde a primeira versão. O Brasil é o mercado de referência, onde a qualidade de endereço é mais forte.

### Diferenciais

- **Endereços certos**, com a base do IBGE (CNEFE) no Brasil, a Overture nos países cobertos e as correções feitas pelos próprios usuários.
- **Preço menor** que os concorrentes diretos, possível pelo custo de infraestrutura quase zero.
- **Offline de verdade** durante a rota.

### Não objetivos

- Navegação curva a curva própria (usamos Waze, Google Maps e Apple Maps).
- Gestão de equipes ou acompanhamento da localização do motorista por terceiros.
- Marketplace de entregas ou intermediação de fretes.
- Gestão de estoque, emissão de nota fiscal ou cobrança do cliente final.
- Roteamento de caminhões com restrições de carga.

### Métricas de sucesso

| Métrica | Meta inicial \[calibrar\] |
| --- | --- |
| Paradas resolvidas sem revisão manual, Brasil | ≥ 90% |
| Paradas resolvidas sem revisão manual, países com Overture | ≥ 80% |
| Usuários gratuitos que atingem o limite de paradas | acompanhar |
| Conversão do teste grátis em assinatura | ≥ 25% |
| Retenção de assinantes no 3º mês | ≥ 60% |
| Custo de APIs pagas por assinante, por país | < 5% da receita líquida do país |

## 2. Glossário

| Termo | Significado |
| --- | --- |
| Rota (route) | Conjunto de paradas de um motorista para um período de trabalho. Nunca significa rota HTTP; para isso usamos "endpoint". |
| Parada (stop) | Um endereço a visitar dentro de uma rota. Pode reunir vários pacotes. |
| Pacote | Item a entregar. Vários pacotes do mesmo endereço formam uma única parada. |
| Agrupamento | Junção automática de entradas com o mesmo endereço numa só parada. |
| Trecho (leg) | Caminho entre duas paradas consecutivas (ou entre a partida e a primeira parada). |
| Partida / chegada | Pontos de início e fim da rota. A chegada é opcional. |
| Otimização | Cálculo da ordem das paradas que minimiza o tempo total, respeitando janelas e tempos de serviço. |
| Job | Tarefa assíncrona processada pelo worker (otimizar, geocodificar lote). |
| Geocodificação | Transformar um endereço em coordenada. |
| Fonte (source) | De onde veio a coordenada: `user_pin`, `cnefe`, `overture`, `interpolated`, `here`. |
| Confiança (confidence) | Número de 0 a 1 que indica quanto confiamos na coordenada. |
| Pino | Marcador da parada no mapa. "Pino movido" é quando o usuário arrasta para corrigir. |
| Revisão | Etapa em que o usuário confere paradas de baixa confiança antes de otimizar. |
| Janela de horário | Intervalo em que a entrega deve acontecer. |
| Tempo de serviço | Tempo parado em cada entrega (estacionar, entregar). |
| Comprovante | Foto e/ou observação que registram a entrega. |
| Outbox | Fila local no celular com mudanças feitas offline, esperando sincronização. |
| Nível de geocodificação do país | Classificação que define de onde vêm os endereços de um país (seção 20). |
| Entitlement | Direito de acesso concedido pela assinatura. O único é `pro`. |
| Usuário Pro | Usuário com entitlement `pro` ativo. |

## 3. Personas e jornadas

### Carlos, entregador autônomo no Brasil

- 32 anos, faz entregas de marketplace num carro próprio, de 80 a 150 paradas por dia.
- Recebe a lista de endereços como planilha ou texto no WhatsApp, muitas vezes com vários pacotes para o mesmo endereço.
- Usa Waze. Celular Android intermediário, plano de dados limitado.
- Perde sinal em garagens, condomínios e alguns bairros.
- Paga do próprio bolso: preço e economia de combustível importam.

### Lucía, entregadora autônoma no México

- 27 anos, faz entregas de moto para lojas locais, de 30 a 60 paradas por dia.
- Usa o app em espanhol e o Google Maps para navegar.
- Endereços com formato diferente do brasileiro; parte deles sem número ou com referências ("frente al mercado").
- Representa o usuário fora do Brasil: o app precisa funcionar bem na língua dela, mesmo com dados de endereço mais fracos.

### Jornada 1: montar e otimizar a rota

1. Abre o app e toca em "Nova rota".
2. Adiciona paradas de um destes jeitos: cola o texto, importa a planilha ou digita com autocompletar.
3. O app geocodifica, junta endereços repetidos numa parada só (mostrando "3 pacotes") e destaca as paradas que precisam de revisão.
4. Confere as duvidosas e arrasta os pinos errados.
5. Define a partida (localização atual por padrão) e, se quiser, a chegada.
6. Toca em "Otimizar". Em poucos segundos vê a rota no mapa e a lista ordenada com horários previstos.

### Jornada 2: executar a rota

1. Toca em "Iniciar". O app mostra a próxima parada com endereço, complementos, número de pacotes e observações.
2. Toca em "Navegar": o app de navegação escolhido abre com o destino e cuida do caminho, inclusive de desvios.
3. Ao voltar para o app, marca "Entregue" (com foto opcional) ou "Não entregue" (com motivo).
4. O app avança para a próxima parada.
5. Se pular uma parada ou um cliente pedir outro horário, reotimiza as paradas restantes.
6. Tudo funciona sem sinal; as mudanças sobem quando a conexão voltar.

### Jornada 3: fechar o dia

1. Ao concluir a última parada, o app mostra o resumo: entregues, falhas, distância, tempo e economia estimada.
2. A rota fica no histórico.

### Jornada 4: assinar

1. Ao tentar passar de 15 paradas, aparece o paywall com o preço na moeda local e o teste grátis de 7 dias.
2. Assina pela loja. O limite é removido na hora.

## 4. Requisitos funcionais

### Conta

| ID | Requisito |
| --- | --- |
| RF-01 | Entrar com Google, Apple ou e-mail. |
| RF-02 | Ver e editar preferências: idioma, unidade de distância, app de navegação, tempo de serviço padrão. |
| RF-03 | Excluir a própria conta e os dados de dentro do app. |
| RF-04 | Exportar os próprios dados em JSON. |
| RF-05 | Idioma e unidades definidos automaticamente pelo aparelho no primeiro uso, editáveis depois. |

### Rotas e paradas

| ID | Requisito |
| --- | --- |
| RF-10 | Criar, renomear, duplicar e excluir rotas. |
| RF-11 | Adicionar paradas digitando, com autocompletar de logradouro onde houver base local. |
| RF-12 | Adicionar paradas colando texto livre com vários endereços (um por linha). |
| RF-13 | Importar paradas de CSV ou XLSX, com mapeamento de colunas. |
| RF-14 | Editar parada: endereço, complementos, observação, janela de horário, tempo de serviço, prioridade, número de pacotes. |
| RF-15 | Mover o pino de uma parada no mapa. |
| RF-16 | Definir partida (atual ou endereço) e chegada (opcional, ou "voltar à partida"). |
| RF-17 | Limite de paradas por rota: 15 no gratuito, 250 no Pro. |
| RF-18 | Agrupar automaticamente entradas com o mesmo endereço (mesma chave normalizada, ignorando complemento) numa única parada, somando os pacotes e reunindo complementos e observações. O usuário pode desfazer o agrupamento de uma parada. |

### Geocodificação

| ID | Requisito |
| --- | --- |
| RF-20 | Geocodificar cada parada seguindo a cadeia: cache, base local, provedor pago (seção 12). |
| RF-21 | Marcar para revisão paradas com confiança abaixo de 0,7 ou sem coordenada. |
| RF-22 | Pino movido pelo usuário vira referência permanente para aquele endereço. |

### Otimização

| ID | Requisito |
| --- | --- |
| RF-30 | Otimizar a ordem das paradas minimizando o tempo total. |
| RF-31 | Respeitar janelas de horário e tempo de serviço. Paradas impossíveis de atender ficam marcadas como "não encaixadas". |
| RF-32 | Mostrar horário previsto de chegada em cada parada, no fuso da rota. |
| RF-33 | Reotimizar só as paradas pendentes, partindo da posição atual. |
| RF-34 | Reordenar manualmente arrastando, sem nova otimização. |
| RF-35 | Limite de otimizações: 1 por dia no gratuito, ilimitado no Pro (com proteção contra abuso). |

### Execução

| ID | Requisito |
| --- | --- |
| RF-40 | Iniciar a rota e mostrar a próxima parada. |
| RF-41 | Abrir o app de navegação escolhido (Waze, Google Maps ou Apple Maps no iOS) com o destino da parada. |
| RF-42 | Marcar parada como entregue, não entregue (com motivo) ou pulada. |
| RF-43 | Anexar foto e observação ao comprovante. |
| RF-45 | Funcionar sem conexão do início ao fim depois que a rota foi carregada. |
| RF-46 | Mostrar o resumo ao concluir a rota. |
| RF-47 | Com o app aberto, mostrar a posição do motorista no mapa e sugerir marcar a parada como entregue quando ele estiver a menos de 50 m dela. |

### Assinatura

| ID | Requisito |
| --- | --- |
| RF-50 | Plano gratuito com limites de RF-17 e RF-35. |
| RF-51 | Plano Pro mensal com teste grátis de 7 dias, comprado pela App Store ou Google Play, com preço na moeda local. |
| RF-52 | Restaurar compras. |
| RF-53 | Liberação e bloqueio do Pro refletidos no backend em até 1 minuto após o evento da loja. |

### Fora do escopo

- Gestão de equipes, painel de gestor e acompanhamento de motoristas por terceiros.
- Localização em segundo plano.
- Recálculo de trecho após desvio (RF-44, removido): coberto pelo app de navegação.

## 5. Requisitos não funcionais

| ID | Requisito | Meta \[calibrar\] |
| --- | --- | --- |
| RNF-01 | Otimização de 250 paradas, do clique ao resultado | p95 ≤ 10 s |
| RNF-03 | Geocodificação de uma parada | p95 ≤ 1,5 s |
| RNF-04 | Lote de 50 paradas geocodificado na requisição | p95 ≤ 8 s |
| RNF-05 | Latência da API (exceto geocodificação e otimização) | p95 ≤ 300 ms nas Américas; ≤ 500 ms nos demais continentes |
| RNF-07 | Abertura do app (partida a frio) | ≤ 3 s em Android intermediário |
| RNF-08 | Consumo de bateria com o app aberto na tela de execução | ≤ 6% por hora |
| RNF-09 | Dados móveis em um dia de 150 paradas, sem fotos | ≤ 15 MB |
| RNF-10 | Disponibilidade da API | 99,5% ao mês |
| RNF-11 | Perda máxima de dados em falha (RPO) | 5 minutos |
| RNF-12 | Tempo máximo para restaurar (RTO) | 4 horas |
| RNF-13 | Tamanho máximo de rota | 250 paradas (após agrupamento) |
| RNF-14 | Versões mínimas | Android 8 (API 26), iOS 15 |
| RNF-15 | Idiomas | português (Brasil), inglês, espanhol |
| RNF-16 | Acessibilidade | botões principais com área de toque ≥ 48 dp, contraste AA, uso com uma mão |
| RNF-17 | Localização regional | unidades (km ou milhas), datas, horas, números e moeda no formato do usuário |

## 6. Telas do app

Todas as telas nos três idiomas, sem texto fixo no código.

| # | Tela | Conteúdo e ações | Estados |
| --- | --- | --- | --- |
| 1 | Login | Botões Google, Apple, e-mail. Link para termos e política de privacidade no idioma do usuário. | — |
| 2 | Minhas rotas | Lista de rotas com nome, data, número de paradas e status. Botão "Nova rota". | Vazia (explica como começar); sem conexão (mostra rotas salvas no aparelho) |
| 3 | Nova rota / editar paradas | Busca com autocompletar (onde houver base local). Colar lista, importar planilha. Lista de paradas com indicador de revisão e de pacotes agrupados ("3 pacotes"). Contador "12 de 15 paradas" no plano gratuito. | Geocodificando (progresso); limite atingido (abre o paywall) |
| 4 | Importar planilha | Prévia das primeiras linhas. Mapeamento: endereço, complemento, observação, janela. Resultado: "180 linhas viraram 120 paradas". | — |
| 5 | Revisão de pinos | Mapa com as paradas de baixa confiança, uma por vez. "Está certo", arrastar pino, editar endereço, remover parada. Fonte em linguagem simples ("encontrado pelo código postal", "posição aproximada"). | — |
| 6 | Configurar e otimizar | Partida (padrão: localização atual), chegada, horário de saída. Botão "Otimizar". | Otimizando (animação, cancelável) |
| 7 | Rota otimizada | Mapa com a rota e paradas numeradas; lista com horários previstos. Totais: distância (na unidade do usuário), duração, hora de término. Iniciar, reordenar manualmente, reotimizar, editar paradas. | Paradas não encaixadas (lista com o motivo) |
| 8 | Execução | Cartão da próxima parada: número, endereço, complementos, pacotes, observação, horário previsto. Botões grandes: "Navegar", "Entregue", "Não entregue". Mapa com o trecho atual e a posição do motorista (app aberto). Sugestão "Chegou? Marcar como entregue" a menos de 50 m. Secundárias: pular, reotimizar restantes, ver lista. | Indicador discreto de sincronização pendente |
| 9 | Comprovante | Câmera, observação, motivo (se não entregue: ausente, endereço não encontrado, recusado, outro). | — |
| 10 | Resumo do dia | Entregues, falhas, distância, tempo, economia estimada em relação à ordem original. | — |
| 11 | Paywall | Benefícios do Pro, preço na moeda local, teste grátis, "Restaurar compras", links de termos. | — |
| 12 | Configurações | Idioma, unidade de distância, app de navegação, tempo de serviço padrão, assinatura, exportar dados, excluir conta, sair. | — |

## 7. Arquitetura geral

&#91;embedded content: arquitetura geral · app, borda, API, banco, worker e serviços de mapa\]

Só o Caddy fica exposto: o app chega à API por HTTPS com o token do Firebase e busca tiles e fotos direto no R2. O Postgres serve de banco, fila e cache; o worker é acordado por NOTIFY e chama VROOM, Valhalla, libpostal e, só como fallback, a HERE.

## 8. Decisões registradas (resumo dos ADRs)

| ADR | Decisão | Motivo | Reavaliar quando |
| --- | --- | --- | --- |
| 001 | FastAPI + Postgres/PostGIS + uv | Stack conhecida; PostGIS para geografia | — |
| 002 | Valhalla com o planeta inteiro + VROOM (substitui OSRM + roteamento hospedado) | Lançamento global sem custo por requisição de roteamento | Disco ou tempo de build virarem gargalo |
| 003 | Postgres como fila e cache; sem Redis | Um serviço a menos | Fila acima de milhares de jobs/s |
| 004 | Geocodificação em cadeia: cache → base local → pago → pino | Bases abertas resolvem a maior parte sem custo | Taxa de acerto local baixa num país relevante |
| 005 | HERE como fallback com retenção de 30 dias | Dados proprietários, barata; Google incompatível com MapLibre | Gasto mensal alto ou acerto baixo |
| 006 | Firebase só para autenticação | Login pronto e gratuito até 50 mil usuários ativos/mês | — |
| 007 | RevenueCat, só plano mensal, entitlement `pro` | Novos planos não mudam código | — |
| 008 | MapLibre + PMTiles no R2; navegação por deep link | Sem cobrança por carregamento de mapa | — |
| 009 | Níveis de geocodificação por país com `country_config` | Qualidade de endereço varia por país | — |
| 010 | Hetzner em Ashburn, docker compose | Latência razoável para as Américas; operação simples | Latência alta em mercados fora das Américas |
| 011 | App offline com drift + outbox | Entregador perde sinal com frequência | — |
| 012 | Dados pessoais com prazos de retenção definidos | LGPD, GDPR e confiança dos usuários | Mudança regulatória |
| 013 | Versão 1: 250 paradas, agrupamento de endereços, localização só com o app aberto, sem gestão de equipes | Foco no autônomo; o app de navegação trata desvios; simplifica lojas e privacidade | — |
| 014 | Lançamento global, app em pt/en/es, preço por país | Não controlamos de onde vêm os usuários; custo marginal baixo | — |
| 015 | `addresses.street_type`: tipo do logradouro separado do nome | A busca compara o nome sem o tipo e acha "Passagem Paraíba" quando a base tem "Avenida Paraíba" | — |
| 016 | O cache guarda também "não encontrado" e confiança baixa da HERE, por 30 dias; `geocode_cache` aceita local nulo e guarda rótulo, bairro e tipo do resultado | Não pagar duas vezes pela mesma consulta; mostrar o resultado sem nova consulta | Cache crescer demais |
| 017 | Bairro digitado diferente do bairro encontrado → parada vai para conferência | Ruas homônimas ("Rua Dois" em cada loteamento) eram o principal erro sem aviso: em Macapá caiu de 12% para 4% | Conferências demais (Macapá foi de 22% para 38%) \[calibrar\] |
| 018 | `stops.created_at` | Ordem estável das paradas antes de otimizar e para calcular a distância original | — |
| 019 | Testes num banco separado do Postgres do compose (`rotas_test`) em vez de testcontainers; modelos ORM num só arquivo (`app/models.py`) | Pouca memória na máquina de desenvolvimento; evita importações circulares | CI com Postgres de serviço |
| 020 | `stops.geocode_label` e `stops.district`: endereço como foi encontrado e bairro | A lista mostra "Rua X, 123 · Bairro" sem nova consulta; o bairro ajuda o motorista a notar pino no lugar errado | — |
| 021 | Autocompletar (RF-11) em três camadas: base local (CNEFE; Overture depois) → HERE Autosuggest só se a base não achar, com 4+ letras, até 100 sugestões pagas por usuário/dia e dentro do teto diário → texto livre. Índice `street_index` (view materializada de ruas); `usage_daily.suggestions_paid`; `POST /stops` aceita `pick` (sugestão escolhida entra já localizada) | Fora do Brasil e em ruas novas a base local não basta; a chave da HERE fica só no servidor; sugestão em menos de 0,1 s sem varrer milhões de endereços; não pagar duas vezes pela mesma parada | Gasto com sugestões pagas alto \[calibrar\] |
| 022 | Execução: `status: "pending"` em `/complete` desfaz; `POST /routes/{id}/finish` encerra antes do fim (pendentes ficam); a rota encerra sozinha quando não sobra parada pendente na ordem, e desfazer reabre; concluir parada de rota otimizada não iniciada a inicia; `/sync` aceita `route.start`, `stop.complete`, `route.finish`; conflito pela mudança mais recente no relógio do celular (igual = reenvio, aceito); foto só vale em `proofs/{usuário}/{rota}/`; reotimizar o restante com a rota em andamento mantém o status e continua a numeração | Toque errado é comum com pressa; o motorista nem sempre termina tudo; sem sinal a ordem de chegada das mudanças não é garantida; o reenvio após resposta perdida não pode duplicar efeito | Relógio do celular errado decide conflito \[aceitável: só a mesma pessoa mexe na rota\] |
| 023 | Comprovante: `stops.proof_note` guarda a observação do motorista ao concluir (o recado do cliente fica em `notes`); preferência `proof_on_delivery` (padrão ligado): "Entregue" abre o comprovante, desligado marca direto; "Não entregue" sempre abre (precisa do motivo) | Observação de entrega apagava o recado do cliente; foto em toda entrega custa um toque a mais em dias de 100+ paradas, mas é a regra de algumas empresas | Motorista desliga e depois precisa da foto \[ele pode religar a qualquer momento\] |

## 9. Infraestrutura e deploy

### Servidores

- **Produção:** servidor Hetzner em Ashburn com vCPU dedicada, 32 GB de RAM \[calibrar\] e disco suficiente para os tiles do Valhalla do planeta, o Postgres com as bases de endereço e folga para atualizar. Confirmar os requisitos atuais do Valhalla para o planeta antes de escolher o servidor.
- **Build dos tiles do Valhalla:** feito mensalmente numa máquina temporária maior, cobrada por hora e apagada depois; os tiles prontos são copiados para produção.
- **Evolução:** Postgres em servidor próprio → roteamento em servidor próprio → réplica de roteamento na Europa se a latência pesar → API e worker escalando horizontalmente.

### Serviços (docker compose)

`caddy`, `api`, `worker`, `db` (postgis/postgis:16), `valhalla`, `vroom` (`VROOM_ROUTER=valhalla`), `libpostal`. Só o Caddy expõe portas (80, 443); todo o resto fica na rede interna.

### Armazenamento externo

- **Cloudflare R2:** tiles PMTiles do planeta (público, via CDN) e fotos de comprovante (privado, acesso por URL pré-assinada).
- **Backups:** Hetzner Object Storage ou Backblaze B2.

### Ambientes

| Ambiente | Onde | Roteamento | Endereços |
| --- | --- | --- | --- |
| local | docker compose no computador | uma cidade | amostra sintética + uma cidade do CNEFE |
| staging | VM pequena | América do Sul | Brasil + amostra da Overture |
| prod | servidor principal | planeta | CNEFE + Overture (todos os países cobertos) |

### CI/CD (GitHub Actions)

| Gatilho | O que roda |
| --- | --- |
| PR | `uv sync` → `ruff check` → `ruff format --check` → `pyright` → `pytest -m "not slow"`. App: `flutter analyze` → `flutter test` (inclui checagem de traduções). |
| Merge na main | Build da imagem → GHCR → deploy em staging → migrations → smoke test no `/health`. |
| Tag `v*` | Deploy em prod via SSH (`alembic upgrade head`, depois `docker compose pull && up -d`). |
| Noturno | Testes slow (VROOM e Valhalla reais com extrato pequeno). |

### App

- Flavors `dev`, `staging`, `prod`, cada um com seu projeto Firebase, URL de API e chave pública do RevenueCat.
- Distribuição de testes: Firebase App Distribution ou TestFlight e faixa interna do Play.
- Página da loja, capturas de tela e descrição em português, inglês e espanhol.

## 10. Backend: estrutura e convenções

### Stack

Python 3.12, FastAPI, Pydantic v2, SQLAlchemy 2 (async) + asyncpg, GeoAlchemy2, Alembic, httpx, firebase-admin, structlog, sentry-sdk. Ferramentas: uv, ruff, pyright, pytest, testcontainers, respx.

### Estrutura de pastas

```
app/
├── main.py  config.py  db.py  worker.py
├── core/          auth.py  errors.py  logging.py  plans.py  countries.py
├── infra/         queue.py  storage.py  rate_limit.py
├── users/         models.py  schemas.py  service.py  router.py
├── routes/        models.py  schemas.py  service.py  router.py
├── stops/         models.py  schemas.py  service.py  router.py  importer.py  grouping.py
├── geocoding/     types.py  normalize.py  rules_br.py  libpostal.py  local.py
│                  cache.py  service.py  jobs.py  maintenance.py  providers/
├── optimization/  vroom.py  valhalla.py  polyline.py  jobs.py
├── billing/       router.py  service.py
├── sync/          router.py  service.py
└── privacy/       router.py  service.py  retention.py
scripts/           load_cnefe.py  load_overture.py  build_valhalla_tiles.sh  eval_geocoding.py
tests/             unit/  integration/  golden/  conftest.py
```

### Camadas

| Camada | Responsabilidade |
| --- | --- |
| router | HTTP, validação, autenticação. Sem regra de negócio. |
| service | Regras de negócio. Não importa FastAPI. |
| models | Tabelas. |
| infra | Tudo que pode ser trocado, atrás de `Protocol`. |

### Convenções

- Tudo async.
- Consultas espaciais e de busca aproximada com `text()` e parâmetros nomeados.
- Coordenadas sempre (lon, lat) internamente; conversão só na borda com APIs externas.
- Datas sempre com fuso, armazenadas em UTC; cada rota guarda o fuso do local.
- Configuração só via settings.
- Exceções de domínio em `core/errors.py`, convertidas em HTTP num só lugar.
- A API devolve códigos de erro e de estado; textos para o usuário são traduzidos no app. Mensagens da API em inglês, só para depuração.
- Distâncias sempre em metros e durações em segundos na API; conversão de unidades só no app.
- Logs estruturados, sem dados pessoais (seção 21).

## 11. Modelo de dados

Extensões: `postgis`, `pg_trgm`, `unaccent`, `pgcrypto`.

| Tabela | Para que serve |
| --- | --- |
| `users` | Conta, idioma, país principal, estado do Pro, preferências |
| `routes` | Rota com partida, chegada, fuso, status e totais |
| `stops` | Paradas com endereço, agrupamento, geocodificação, janela, sequência e status |
| `route_legs` | Trechos com polyline e distância/duração |
| `jobs` | Fila de jobs (otimizar, geocodificar lote) |
| `geocode_cache` | Cache por país e endereço normalizado, sem vínculo com usuário |
| `geocode_log` | Log de geocodificação sem endereço (fonte, confiança, custo) |
| `addresses` | Bases de endereço (CNEFE, Overture), particionada por país |
| `municipalities`, `cep_ranges` | Auxiliares do Brasil |
| `country_boundaries` | Polígonos dos países, para descobrir o país da rota |
| `country_config` | Nível de geocodificação, limite gratuito, interruptor e teto de gasto por país |
| `billing_events` | Eventos do RevenueCat (idempotentes) |
| `usage_daily` | Uso diário para os limites do plano |

```sql
-- Usuários
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  firebase_uid TEXT UNIQUE NOT NULL,
  email TEXT,
  display_name TEXT,
  country CHAR(2),                              -- país principal de uso
  locale TEXT NOT NULL DEFAULT 'pt-BR',         -- pt-BR | en | es
  pro_until TIMESTAMPTZ,
  pro_status TEXT,                              -- active | in_trial | billing_issue | expired
  prefs JSONB NOT NULL DEFAULT '{}',            -- nav_app, service_time_s, units (km|mi)
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  last_seen_at TIMESTAMPTZ,
  deleted_at TIMESTAMPTZ
);

-- Rotas
CREATE TABLE routes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  country CHAR(2),
  timezone TEXT,                                -- ex.: America/Sao_Paulo
  start_location GEOGRAPHY(Point, 4326),
  start_address TEXT,
  end_mode TEXT NOT NULL DEFAULT 'none',        -- none | return | address
  end_location GEOGRAPHY(Point, 4326),
  end_address TEXT,
  departure_at TIMESTAMPTZ,
  status TEXT NOT NULL DEFAULT 'draft',         -- draft | optimizing | optimized | in_progress | done
  current_leg INT NOT NULL DEFAULT 0,
  total_distance_m INT,
  total_duration_s INT,
  original_distance_m INT,
  started_at TIMESTAMPTZ,
  finished_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX ON routes (user_id, created_at DESC);

-- Paradas
CREATE TABLE stops (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  route_id UUID NOT NULL REFERENCES routes(id) ON DELETE CASCADE,
  raw_address TEXT NOT NULL,
  address_key TEXT,
  complements TEXT[] NOT NULL DEFAULT '{}',
  package_count INT NOT NULL DEFAULT 1,
  location GEOGRAPHY(Point, 4326),
  geocode_source TEXT,
  geocode_confidence REAL,
  geocode_label TEXT,                           -- endereço como foi encontrado (ADR-020)
  district TEXT,                                -- bairro (ADR-020)
  needs_review BOOLEAN NOT NULL DEFAULT false,
  time_window_start TIME,
  time_window_end TIME,
  service_time_s INT NOT NULL DEFAULT 60,
  priority SMALLINT NOT NULL DEFAULT 0,
  sequence INT,
  unassigned_reason TEXT,
  eta TIMESTAMPTZ,
  status TEXT NOT NULL DEFAULT 'pending',       -- pending | delivered | failed | skipped
  failure_reason TEXT,                          -- absent | not_found | refused | other
  proof_photo_key TEXT,
  proof_note TEXT,                              -- observação do comprovante (ADR-023)
  notes TEXT,
  completed_at TIMESTAMPTZ,
  client_updated_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT clock_timestamp(),   -- ADR-018
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX ON stops (route_id, sequence);
CREATE INDEX ON stops (route_id, address_key);
CREATE INDEX ON stops (route_id, created_at);

-- Trechos
CREATE TABLE route_legs (
  route_id UUID REFERENCES routes(id) ON DELETE CASCADE,
  idx INT,
  from_stop_id UUID,
  to_stop_id UUID,
  polyline6 TEXT NOT NULL,
  distance_m INT NOT NULL,
  duration_s INT NOT NULL,
  PRIMARY KEY (route_id, idx)
);

-- Jobs
CREATE TABLE jobs (
  id BIGSERIAL PRIMARY KEY,
  kind TEXT NOT NULL,                           -- optimize_route | geocode_stops
  user_id UUID,
  payload JSONB NOT NULL,
  status TEXT NOT NULL DEFAULT 'queued',        -- queued | running | done | failed | canceled
  attempts INT NOT NULL DEFAULT 0,
  result JSONB,
  error TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  started_at TIMESTAMPTZ,
  finished_at TIMESTAMPTZ
);
CREATE INDEX ON jobs (status, created_at);
CREATE INDEX ON jobs (user_id, kind, created_at);

-- Cache de geocodificação
CREATE TABLE geocode_cache (
  country CHAR(2),
  normalized_address TEXT,
  location GEOGRAPHY(Point, 4326),              -- nulo = "não encontrado" guardado (ADR-016)
  source TEXT NOT NULL,
  confidence REAL,
  hits INT NOT NULL DEFAULT 1,
  expires_at TIMESTAMPTZ,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  label TEXT,                                   -- ADR-016
  district TEXT,
  result_type TEXT,
  PRIMARY KEY (country, normalized_address)
);
CREATE INDEX ON geocode_cache (expires_at) WHERE expires_at IS NOT NULL;

-- Log de geocodificação (sem endereço)
CREATE TABLE geocode_log (
  id BIGSERIAL PRIMARY KEY,
  country CHAR(2),
  source TEXT,
  confidence REAL,
  paid_call BOOLEAN NOT NULL DEFAULT false,
  duration_ms INT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Bases de endereço (uma partição por país, criada pelo script de carga)
CREATE TABLE addresses (
  id BIGSERIAL,
  country CHAR(2) NOT NULL,
  postcode TEXT,
  street_type TEXT,                             -- rua | avenida | travessa... (ADR-015)
  street_norm TEXT,                             -- nome sem o tipo
  number TEXT,
  number_int INT,
  neighborhood TEXT,
  city TEXT,
  city_code TEXT,
  location GEOGRAPHY(Point, 4326) NOT NULL,
  source TEXT NOT NULL,                         -- cnefe | overture
  quality SMALLINT
) PARTITION BY LIST (country);

-- Auxiliares
CREATE TABLE municipalities (code TEXT PRIMARY KEY, name_norm TEXT, uf CHAR(2));   -- Brasil
CREATE TABLE cep_ranges (cep_start CHAR(8), cep_end CHAR(8), city_code TEXT);       -- Brasil
CREATE TABLE country_boundaries (country CHAR(2) PRIMARY KEY, geom GEOGRAPHY(MultiPolygon, 4326));

-- Configuração por país
CREATE TABLE country_config (
  country CHAR(2) PRIMARY KEY,
  geocoding_tier TEXT NOT NULL DEFAULT 'paid',  -- cnefe | overture | paid
  free_max_stops INT NOT NULL DEFAULT 15,
  enabled BOOLEAN NOT NULL DEFAULT true,
  monthly_paid_budget_usd NUMERIC NOT NULL DEFAULT 20   -- [calibrar]
);

-- Assinatura
CREATE TABLE billing_events (
  id TEXT PRIMARY KEY,
  user_id UUID,
  type TEXT,
  payload JSONB,
  received_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Uso diário (limites do plano)
CREATE TABLE usage_daily (
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  day DATE,
  optimizations INT NOT NULL DEFAULT 0,
  suggestions_paid INT NOT NULL DEFAULT 0,      -- autocompletar pago (ADR-021)
  PRIMARY KEY (user_id, day)
);

-- Índice de ruas para o autocompletar (ADR-021); atualizado após cada carga de base
CREATE MATERIALIZED VIEW street_index AS
  SELECT country, city_code, street_type, street_norm, neighborhood, count(*) AS addresses,
         ST_Centroid(ST_Collect(location::geometry))::geography AS center
  FROM addresses GROUP BY country, city_code, street_type, street_norm, neighborhood;
CREATE INDEX ON street_index USING gin (street_norm gin_trgm_ops);
CREATE INDEX ON street_index USING gist (center);
```

## 12. Geocodificação e agrupamento

### Cadeia

1. **Normalização:** libpostal faz o parse em qualquer idioma. No Brasil, regras próprias completam: extrair CEP, separar complemento, expandir abreviações, achar código do município. Outros países recebem regras próprias só quando o volume justificar.
2. **Cache** (`geocode_cache`), ignorando entradas expiradas.
3. **Base local:** código postal + número → rua aproximada na cidade → interpolação por vizinhos do mesmo lado.
4. **Provedor pago (HERE)**, se a confiança local ficou abaixo de 0,7 e o país ainda está dentro do teto de gasto.
5. **Revisão manual** no app, se nada resolveu com confiança.

### Fontes por país

| Situação | Fontes |
| --- | --- |
| Brasil | CNEFE 2022 (IBGE) + cache + HERE |
| País coberto pela Overture | Overture + cache + HERE |
| País sem cobertura | HERE + cache |

A Overture é carregada para todos os países que ela cobre, porque custa só disco.

### Agrupamento (RF-18)

- Depois da normalização, entradas da mesma rota com a mesma `address_key` (que ignora o complemento) viram uma única parada.
- `package_count` soma as entradas; `complements` reúne os complementos distintos; observações são concatenadas.
- A geocodificação roda uma vez por endereço agrupado, o que também reduz chamadas pagas.
- O limite de paradas (RF-17) é contado depois do agrupamento.
- Desfazer o agrupamento separa a parada em uma por entrada original, todas com a mesma coordenada.
- Janelas de horário diferentes no mesmo endereço: vale a interseção; se não houver interseção, as entradas não são agrupadas.

### Regras de cache

- Cache permanente: CNEFE, Overture e pinos movidos pelo usuário.
- Cache temporário (30 dias): HERE.
- `user_pin` nunca é sobrescrito.
- "Não encontrado" e confiança baixa da HERE também são gravados por 30 dias, para não pagar de novo (ADR-016).
- Pino confirmado sem mover não vira `user_pin`.
- Bairro digitado diferente do bairro do resultado manda a parada para conferência (ADR-017).

### Tabela de confiança \[calibrar\]

| Situação | Confiança |
| --- | --- |
| Pino movido pelo usuário | 1,0 |
| CEP + número, CNEFE nível 1 | 0,95 |
| CEP + número, CNEFE nível 2 | 0,90 |
| Código postal + número, Overture | 0,85 |
| CEP + número, CNEFE nível 3 ou mais | 0,75 |
| Interpolação entre dois vizinhos | 0,65 |
| Rua aproximada + número | 0,6 + 0,3 × similaridade |
| Vizinho único a até 20 números | 0,55 |
| HERE | `queryScore` |

Detalhes completos (regex, abreviações, SQL, contrato da HERE): `docs/specs/001-geocoding/plan.md`.

## 13. Roteamento e otimização

### Componentes

- **Roteamento:** Valhalla com os dados do planeta inteiro, gerados a partir do OpenStreetMap e atualizados mensalmente.
- **Otimização:** VROOM, usando o Valhalla para a matriz de tempos.
- **Perfil:** carro no lançamento. O Valhalla já tem perfis para moto e bicicleta, o que deixa a inclusão barata.

### Job `optimize_route`

1. A API valida o plano e o limite diário, muda a rota para `optimizing`, grava o job e devolve 202.
2. O worker pega o job (`SKIP LOCKED`), carrega rota e paradas pendentes com coordenada.
3. Monta o problema do VROOM: um veículo, partida, chegada (se houver), janelas em segundos desde a saída (no fuso da rota), tempo de serviço (com acréscimo moderado por pacote \[calibrar\]), prioridade.
4. Lê a resposta: ordem das paradas, horários, não encaixadas e geometria.
5. Divide a geometria em trechos e grava `route_legs` (polyline com precisão 6).
6. Grava `sequence`, `eta` e `unassigned_reason` nas paradas, e os totais na rota.
7. Calcula `original_distance_m` (ordem de inserção) na primeira otimização, para mostrar a economia.
8. Marca o job como `done`.

Em erro: até 3 tentativas com espera crescente; depois `failed` e a rota volta para `draft`.

### Outras operações

- **Reotimizar restantes (RF-33):** novo job só com paradas `pending`, partindo da posição atual informada pelo app.
- **Reordenar manualmente (RF-34):** só atualiza `sequence` e recalcula trechos e horários com o Valhalla, sem VROOM.

## 14. Contrato da API

Prefixo `/v1`. Autenticação `Authorization: Bearer <token Firebase>` em tudo, exceto `/health` e o webhook. Respostas em JSON, datas em ISO 8601 com fuso, distâncias em metros, durações em segundos.

### Endpoints

| Método | Endpoint | RF |
| --- | --- | --- |
| GET | `/health` | — |
| GET | `/me` | RF-02 |
| PATCH | `/me` | RF-02, RF-05 |
| DELETE | `/me` | RF-03 |
| GET | `/me/export` | RF-04 |
| GET | `/routes` | RF-10 |
| POST | `/routes` | RF-10 |
| GET | `/routes/{id}` | RF-10 |
| PATCH | `/routes/{id}` | RF-10, RF-16 |
| DELETE | `/routes/{id}` | RF-10 |
| POST | `/routes/{id}/duplicate` | RF-10 |
| POST | `/routes/{id}/stops` | RF-11, RF-12, RF-18 |
| POST | `/routes/{id}/stops/import` | RF-13, RF-18 |
| PATCH | `/stops/{id}` | RF-14, RF-15 |
| DELETE | `/stops/{id}` | RF-14 |
| POST | `/stops/{id}/ungroup` | RF-18 |
| PUT | `/routes/{id}/order` | RF-34 |
| POST | `/routes/{id}/optimize` | RF-30, RF-33 |
| GET | `/jobs/{id}` | — |
| POST | `/jobs/{id}/cancel` | — |
| POST | `/routes/{id}/start` | RF-40 |
| POST | `/routes/{id}/finish` | RF-46 (ADR-022) |
| POST | `/stops/{id}/complete` | RF-42 |
| POST | `/stops/{id}/photo-url` | RF-43 |
| POST | `/sync` | RF-45 |
| GET | `/geocode/suggest` | RF-11 |
| POST | `/webhooks/revenuecat` | RF-53 |

### Exemplos

**POST /v1/routes**

```json
// requisição
{ "name": "Terça 25/11", "departure_at": "2026-11-25T08:00:00-03:00",
  "start": { "lon": -51.1477, "lat": -29.7604 }, "end_mode": "return" }

// 201
{ "id": "6f1c...", "name": "Terça 25/11", "status": "draft",
  "country": "BR", "timezone": "America/Sao_Paulo", "stops": [] }
```

**POST /v1/routes/{id}/stops**

```json
// requisição
{ "stops": [
  { "raw_address": "R. Independência, 1234 ap 302, São Leopoldo", "notes": "Deixar na portaria" },
  { "raw_address": "Rua Independencia 1234 apto 101 São Leopoldo" },
  { "raw_address": "Av. Dom João Becker 500" }
]}

// 200 (até 50 entradas)
{ "stops": [
  { "id": "a1...", "raw_address": "R. Independência, 1234 ap 302, São Leopoldo",
    "complements": ["AP 302", "AP 101"], "package_count": 2,
    "location": { "lon": -51.15, "lat": -29.76 },
    "geocode_source": "cnefe", "geocode_confidence": 0.95, "needs_review": false },
  { "id": "a2...", "raw_address": "Av. Dom João Becker 500",
    "complements": [], "package_count": 1,
    "location": { "lon": -51.14, "lat": -29.75 },
    "geocode_source": "interpolated", "geocode_confidence": 0.65, "needs_review": true }
],
  "summary": { "entries": 3, "stops": 2, "grouped": 1 } }

// 202 (acima de 50 entradas)
{ "job_id": 1842, "status": "queued" }
```

**PATCH /v1/stops/{id}** (mover pino)

```json
{ "location": { "lon": -51.1412, "lat": -29.7533 }, "pin_moved": true }
```

**POST /v1/routes/{id}/optimize**

```json
// requisição (opcional)
{ "mode": "full" }
{ "mode": "remaining", "from": { "lon": -51.14, "lat": -29.75 } }

// 202
{ "job_id": 1843, "status": "queued" }
```

**GET /v1/jobs/{id}**

```json
{ "id": 1843, "kind": "optimize_route", "status": "done",
  "result": { "route_id": "6f1c...", "unassigned": 1 } }
```

**GET /v1/routes/{id}** (otimizada)

```json
{ "id": "6f1c...", "status": "optimized", "current_leg": 0, "timezone": "America/Sao_Paulo",
  "total_distance_m": 48210, "total_duration_s": 15840, "original_distance_m": 71900,
  "stops": [
    { "id": "a2...", "sequence": 1, "package_count": 1,
      "eta": "2026-11-25T08:14:00-03:00", "status": "pending" },
    { "id": "a1...", "sequence": 2, "package_count": 2,
      "eta": "2026-11-25T08:27:00-03:00", "status": "pending" }
  ],
  "legs": [
    { "idx": 0, "from_stop_id": null, "to_stop_id": "a2...", "polyline6": "...",
      "distance_m": 3120, "duration_s": 780 }
  ],
  "unassigned": [ { "stop_id": "a9...", "reason": "time_window" } ]
}
```

**POST /v1/stops/{id}/complete**

```json
{ "status": "failed", "failure_reason": "absent", "notes": "Ninguém atendeu",
  "photo_key": "proofs/6f1c/a1.webp", "client_updated_at": "2026-11-25T09:02:11-03:00" }
```

**POST /v1/sync**

```json
// requisição
{ "changes": [
  { "id": "c-001", "type": "stop.complete", "stop_id": "a1...",
    "data": { "status": "delivered" }, "client_updated_at": "2026-11-25T09:02:11-03:00" },
  { "id": "c-002", "type": "stop.move_pin", "stop_id": "a2...",
    "data": { "lon": -51.14, "lat": -29.75 }, "client_updated_at": "2026-11-25T09:05:40-03:00" }
]}

// 200
{ "results": [
  { "id": "c-001", "status": "applied" },
  { "id": "c-002", "status": "stale", "server_updated_at": "2026-11-25T09:06:00-03:00" }
]}
```

### Formato de erro

```json
{ "error": { "code": "plan_limit_stops", "message": "Free plan stop limit reached.",
             "details": { "limit": 15, "current": 15 } } }
```

O app mostra ao usuário o texto traduzido correspondente ao `code`; `message` serve só para depuração.

### Catálogo de erros

| HTTP | Código | Quando | O app faz |
| --- | --- | --- | --- |
| 400 | `validation_error` | Entrada inválida | Mostra o campo com erro |
| 401 | `invalid_token` | Token ausente ou expirado | Renova o token e repete uma vez |
| 402 | `plan_limit_stops` | Passou do limite de paradas | Abre o paywall |
| 402 | `plan_limit_optimizations` | Passou do limite diário | Abre o paywall |
| 403 | `forbidden` | Recurso de outro usuário | Mensagem genérica |
| 403 | `country_disabled` | País desligado | Mensagem explicando |
| 404 | `not_found` | Recurso não existe | Volta para a lista |
| 409 | `route_busy` | Rota já está otimizando | Mostra progresso do job existente |
| 409 | `invalid_state` | Ação incompatível com o status da rota | Recarrega a rota |
| 413 | `route_too_large` | Mais de 250 paradas após agrupamento | Mensagem |
| 422 | `no_geocoded_stops` | Otimizar sem paradas com coordenada | Leva à revisão |
| 429 | `rate_limited` | Excesso de requisições | Espera e tenta de novo |
| 503 | `routing_unavailable` | Roteamento fora | Tenta de novo; mantém rota anterior |

## 15. Fluxos principais

### Otimização

&#91;embedded content: fluxo de otimização · 6 participantes, 13 mensagens\]

A API só grava o job e devolve 202; o app acompanha por polling em `/jobs/{id}` até o status `done` e então busca a rota otimizada.

### Sincronização offline

&#91;embedded content: sincronização offline · drift + outbox\]

A tela nunca espera a rede: a ação vai para o drift e a outbox, e o SyncService envia o lote quando a conexão volta. Itens `stale` são resolvidos baixando a versão do servidor.

### Assinatura

&#91;embedded content: fluxo de assinatura · RevenueCat e lojas\]

O SDK libera o Pro assim que a loja confirma; o backend confirma pelo webhook em até 1 minuto (RF-53) e, se divergirem, vale o backend.

## 16. Autenticação

- Firebase Authentication apenas; dados no Postgres.
- **Métodos:** Google, Apple, e-mail. Telefone fica para depois, via código próprio + `create_custom_token`, se os usuários pedirem.
- **Plano Firebase:** Blaze (o Spark limita usuários ativos por dia).
- **Backend:** `verify_id_token` (em threadpool), upsert em `users` pelo `firebase_uid`; no primeiro acesso, `locale` e `country` vêm do app.
- **App:** interceptor do dio coloca o token; em 401, renova e repete uma vez.
- **Testes:** `current_user` substituído por usuário fabricado; Firebase nunca é chamado.

## 17. Pagamentos

- RevenueCat, com `app_user_id = users.id`.
- **Produto:** `pro_monthly`, com teste de 7 dias.
- **Entitlement:** `pro`. Offering default contendo só o mensal.
- **Regra de ouro:** app e backend verificam o entitlement, nunca o produto.
- **Impostos:** nas compras dentro do app, Apple e Google recolhem e repassam os impostos sobre venda na maior parte dos países.

### Preço por país (definido nas lojas)

| Região | Preço |
| --- | --- |
| Brasil | R$ 29,90 |
| EUA, Canadá, Europa ocidental, Austrália | Na faixa dos concorrentes locais \[calibrar\] |
| América Latina | Próximo do preço brasileiro, ajustado à moeda local |
| Demais países | Ajuste automático das lojas |

### Webhook e sincronização

- **Webhook:** autenticado por segredo; grava o evento em `billing_events` (idempotente pelo id); consulta o estado atual no RevenueCat; atualiza `pro_until` e `pro_status`.
- **No app:** o SDK do RevenueCat libera o Pro na hora após a compra; o backend confirma em até 1 minuto (RF-53). Se divergirem, vale o backend, consultado de novo ao abrir o app.
- **Limites:** `core/plans.py` centraliza paradas por rota e otimizações por dia, lendo `country_config`.

## 18. Localização e trânsito

### Localização

- Usada só com o app aberto, com permissão "durante o uso".
- Serve para: partida padrão da rota, ponto de partida da reotimização (RF-33), posição no mapa e sugestão de entrega ao chegar (RF-47).
- Não há localização em segundo plano, serviço em primeiro plano no Android nem envio contínuo de posições ao servidor.
- Desvios de caminho ficam com o app de navegação.

### Trânsito

- Navegação com trânsito fica com Waze, Google Maps ou Apple Maps.
- No horário previsto, fator de pico por faixa horária \[calibrar\].

## 19. App Flutter

### Pacotes

flutter\_riverpod, go\_router, dio, freezed, json\_serializable, drift, maplibre\_gl, geolocator, firebase\_core, firebase\_auth, google\_sign\_in, sign\_in\_with\_apple, purchases\_flutter, image\_picker, flutter\_image\_compress, file\_picker, csv, excel, url\_launcher, connectivity\_plus, flutter\_localizations, intl, sentry\_flutter.

### Estrutura

```
lib/
├── main.dart
├── app/            router.dart  theme.dart  env.dart
├── l10n/           app_pt.arb  app_en.arb  app_es.arb
├── core/
│   ├── api/        api_client.dart  api_error.dart  dto/
│   ├── db/         database.dart  tables.dart  outbox.dart
│   ├── sync/       sync_service.dart
│   ├── location/   location_service.dart  arrival_detector.dart
│   ├── format/     units.dart  dates.dart
│   └── utils/      polyline.dart  geo.dart
└── features/
    ├── auth/  routes/  stops/  review/  optimize/
    ├── run/   proof/   summary/  paywall/  settings/
```

Cada feature: `data/` (repositório API + drift), `domain/` (modelos), `presentation/` (telas e providers).

### Internacionalização

- Todos os textos em arquivos ARB (pt, en, es), gerados com `flutter gen-l10n`.
- Códigos de erro da API mapeados para textos traduzidos em `api_error.dart`.
- Idioma e unidades iniciais pelo aparelho; editáveis nas configurações.
- Datas e horas no fuso da rota, formatadas pelo intl conforme o idioma.
- Distâncias convertidas em `core/format/units.dart` (km ou milhas).
- Teste no CI garante que todas as chaves existem nos três idiomas.

### Offline e sincronização

- **Fonte de verdade na tela:** o banco local (drift). A API alimenta o banco; a tela observa o banco.
- **Ao iniciar a rota:** baixa rota, paradas e trechos para o drift, e a região do mapa para uso offline.
- **Ações durante a rota:** gravam no drift e na outbox, nunca esperam a API.
- **SyncService:** quando há conexão, envia a outbox em lotes para `/sync`; itens `stale` são resolvidos baixando a versão do servidor.
- **Fotos:** comprimidas para WebP (\~200 KB), enviadas direto ao R2 por URL pré-assinada; a chave entra na outbox junto com a conclusão da parada.

### Mapa

- MapLibre com estilo próprio e tiles PMTiles do R2; rótulos no idioma local do mapa.
- Rota como fonte GeoJSON, uma feature por trecho; trecho atual destacado.
- Paradas como CircleLayer (cor por status) + SymbolLayer (número; indicador de pacotes quando houver mais de um).
- Atualização com `setGeoJsonSource`, sem recriar camadas.

### Localização

`location_service.dart` e `arrival_detector.dart`:

- Stream do geolocator ativo só enquanto a tela de execução está visível; pausado ao ir para segundo plano.
- Filtro de distância de 10 m.
- `arrival_detector`: a menos de 50 m da próxima parada, mostra a sugestão "Chegou? Marcar como entregue" (RF-47).
- Permissão pedida no primeiro uso, só "durante o uso", com texto explicando a finalidade.

### Navegação externa

| App | Deep link |
| --- | --- |
| Waze | `waze://?ll=LAT,LON&navigate=yes` |
| Google Maps | `https://www.google.com/maps/dir/?api=1&destination=LAT,LON&travelmode=driving` |
| Apple Maps (iOS) | `https://maps.apple.com/?daddr=LAT,LON&dirflg=d` |

- Esquemas declarados em `<queries>` (Android) e `LSApplicationQueriesSchemes` (iOS).
- Padrão inicial: Waze se instalado; senão Google Maps; no iOS sem nenhum dos dois, Apple Maps.

### Paywall

- Abre quando a API devolve `plan_limit_*` ou ao tentar passar do limite localmente.
- Conteúdo e preço local vêm da offering default do RevenueCat.

## 20. Países

### Disponibilidade

App liberado em todas as lojas, em todos os países. Roteamento igual para todos (Valhalla com o planeta). O que varia por país é a geocodificação.

### Níveis de geocodificação

| `geocoding_tier` | Fontes |
| --- | --- |
| `cnefe` | CNEFE + cache + HERE (Brasil) |
| `overture` | Overture + cache + HERE |
| `paid` | HERE + cache |

- País sem linha em `country_config` usa `paid` com os valores padrão.
- O país da rota vem da coordenada (partida ou primeira parada), por `country_boundaries`, nunca do idioma ou IP.
- Mapas e roteamento são globais desde o início.

### Travas de custo

- Teto mensal baixo de gasto com APIs pagas para todos os países no início \[calibrar\]; alerta a 80%; a 100%, novas consultas pagas do plano gratuito naquele país são suspensas (assinantes continuam normais).
- Limite gratuito menor em países `paid`, se o custo pedir.
- Interruptor `enabled` por país.

### Evolução de um país

- Quando o gasto com a HERE num país crescer, procurar base aberta melhor (dados nacionais oficiais) e carregar.
- Regras de normalização próprias para países com volume relevante.

## 21. Privacidade (LGPD e GDPR)

Esta seção organiza as obrigações para o projeto; não substitui orientação jurídica. Revisar com advogado antes do lançamento.

### Papéis

- **Dados do motorista** (conta, preferências, uso): o app é controlador.
- **Dados dos destinatários** (endereços, nomes em observações, fotos de comprovante): quem decide coletá-los é o motorista. O app atua como operador (na terminologia do GDPR, *processor*). Isso vai nos termos de uso.

### Inventário de dados

| Dado | Titular | Finalidade | Base legal provável | Retenção |
| --- | --- | --- | --- | --- |
| E-mail, nome, uid | motorista | conta | execução de contrato | até excluir a conta |
| Preferências, idioma | motorista | funcionamento | execução de contrato | até excluir a conta |
| Endereços das paradas | destinatário | prestar o serviço | por conta do controlador (motorista) | 90 dias após a rota terminar \[calibrar\] |
| Observações e fotos | destinatário | comprovante | idem | 90 dias \[calibrar\] |
| Localização do motorista | motorista | posição no mapa, partida da rota | execução de contrato | não sai do aparelho; só o ponto de partida informado ao otimizar é gravado na rota |
| Cache de geocodificação | — | eficiência | legítimo interesse | permanente, sem vínculo com usuário ou rota |
| Dados de assinatura | motorista | cobrança | execução de contrato; obrigação legal | conforme exigência fiscal |
| Logs | motorista | segurança, suporte | legítimo interesse | 30 dias, sem dados pessoais |

### Regras técnicas

- **Retenção automática:** job diário em `privacy/retention.py` apaga ou anonimiza conforme a tabela.
- **Cache sem vínculo:** `geocode_cache` não guarda id de usuário, rota ou observações; só o endereço normalizado (sem complemento) e a coordenada.
- **Logs sem dados pessoais:** nunca registrar endereço, observação, e-mail ou coordenada exata; usar ids.
- **Sentry:** filtrar campos sensíveis antes do envio (`before_send`).
- **Exclusão de conta (RF-03):** `DELETE /me` marca `deleted_at`, apaga rotas, paradas e fotos no R2, remove o usuário do Firebase e, em até 30 dias, apaga o registro. Assinatura ativa: avisar que precisa ser cancelada na loja.
- **Exportação (RF-04):** `GET /me/export` devolve JSON com conta, rotas e paradas.
- **Fotos:** bucket privado; URLs pré-assinadas com validade curta.

### Transferência internacional

Os servidores ficam nos EUA, e Firebase e RevenueCat também tratam dados fora do país do usuário. Tanto a LGPD quanto o GDPR exigem mecanismo para transferência internacional (no Brasil, a ANPD regulamentou cláusulas-padrão contratuais; na UE, há cláusulas-padrão próprias). Verificar com advogado os contratos dos fornecedores.

### GDPR (União Europeia e Reino Unido)

- Direitos de acesso, exclusão e portabilidade atendidos por RF-03 e RF-04.
- Empresas de fora da UE que atendem pessoas de lá podem precisar nomear um representante na UE, com exceções. Confirmar com advogado.
- Registro das atividades de tratamento com base no inventário acima.

### Lojas

- Exclusão de conta dentro do app: exigida pela Apple; o Google Play exige também um link web para pedido de exclusão.
- Localização: só "durante o uso", com texto explicando a finalidade nos três idiomas.
- Rótulos de privacidade (App Store) e Segurança dos dados (Play) preenchidos de acordo com o inventário.

### Documentos a produzir

Política de privacidade e termos de uso em português, inglês e espanhol, cobrindo LGPD e GDPR; contato do encarregado (DPO); representante na UE, se aplicável.

## 22. Segurança

- Só Caddy exposto; firewall da Hetzner com SSH restrito a IPs conhecidos e acesso só por chave.
- Segredos em `.env` fora do repositório, com permissão restrita no servidor; no CI, em GitHub Secrets.
- Toda consulta filtra pelo dono do recurso (`user_id`); testes de integração verificam que um usuário não acessa a rota de outro.
- Rate limit por IP no Caddy; limites por usuário no backend.
- Webhook do RevenueCat validado por segredo com comparação em tempo constante.
- Upload de foto: URL pré-assinada com tipo e tamanho máximos (2 MB), chave gerada pelo servidor.
- Importação de planilha: limite de tamanho (5 MB) e de linhas (500 entradas antes do agrupamento); nenhuma fórmula é avaliada.
- Dependências atualizadas pelo Dependabot; `pip-audit` no CI.
- Banco: usuário da aplicação sem permissão de criar ou apagar tabelas; migrations com outro usuário.

## 23. Testes e qualidade

### Backend

| Tipo | O que cobre |
| --- | --- |
| Unitários | Normalização (Brasil e genérica via libpostal), agrupamento, polyline, montagem e leitura do VROOM, limites do plano, interpolação, cálculo de confiança, conversão de fusos |
| Agrupamento | Mesmo endereço com complementos diferentes vira uma parada; janelas sem interseção não agrupam; desfazer agrupamento restaura as entradas; limite contado após o agrupamento |
| Integração | Services e endpoints contra Postgres real (testcontainers), com HTTP externo mockado por respx |
| Concorrência | Dois workers não pegam o mesmo job |
| Autorização | Um teste por endpoint garantindo que o usuário não acessa recurso alheio |
| Países | Geocodificação respeita `geocoding_tier` e o teto de gasto |
| Lentos (noturno) | VROOM + Valhalla reais com extrato de uma cidade, incluindo uma rota de 250 paradas |
| Avaliação de geocodificação | Conjuntos de referência em `tests/golden/` com endereços reais anonimizados do Brasil e de ao menos dois países de língua espanhola e um de língua inglesa |

Cada critério de aceite de spec tem pelo menos um teste citando o identificador.

### App

| Tipo | O que cobre |
| --- | --- |
| Unitários | Polyline, detecção de chegada, outbox, resolução de conflitos, conversão de unidades e formatação de datas |
| Traduções | Todas as chaves presentes em pt, en e es |
| Widget | Telas principais com repositórios falsos, nos três idiomas |
| Integração | Fluxo completo contra staging (criar rota, otimizar, concluir parada offline e sincronizar) |
| Teste de campo | Um dia real de entregas com um motorista antes de cada versão grande |

### Portões de qualidade

PR só entra com testes, lint e tipos passando. Cobertura acompanhada nos módulos `geocoding`, `stops` (agrupamento), `optimization`, `billing`, `sync` e `privacy`.

## 24. Observabilidade

- **Erros:** Sentry no backend, worker e app.
- **Logs:** JSON estruturado com `request_id`, `user_id` e `job_id`.
- **Uptime:** monitor externo no `/health`.

### Painel de métricas

| Grupo | Métricas |
| --- | --- |
| Desempenho | Latência p95 da API por continente; duração da otimização p50/p95 por tamanho; fila de jobs |
| Confiabilidade | Taxa de jobs com falha; erros 5xx; disponibilidade |
| Geocodificação | Acerto por fonte e país; % de revisão manual por país; chamadas pagas por dia |
| Agrupamento | Entradas por rota vs. paradas por rota; agrupamentos desfeitos |
| Custo | Gasto com HERE por país e total |
| Produto | Usuários ativos; rotas por dia; paradas por rota; limite atingido; testes iniciados; conversões; cancelamentos |
| Países e idiomas | Usuários, assinantes, receita e gasto por país; uso por idioma |

### Alertas

- Fila com job esperando mais de 2 minutos.
- Taxa de falha de jobs acima de 5%.
- Gasto de país acima de 80% do teto.
- Gasto total com HERE acima do orçamento mensal.
- Disco acima de 80%.
- Backup que não rodou.

## 25. Runbook

### Deploy

1. Criar tag `vX.Y.Z`.
2. CI roda migrations e sobe as novas imagens.
3. Conferir `/health` e Sentry por 15 minutos.
4. Reverter: `TAG=<anterior> docker compose up -d`. Migrations precisam ser compatíveis com a versão anterior (expandir antes, contrair depois).

### Restaurar backup

1. Subir Postgres novo.
2. `wal-g backup-fetch` do último backup completo + replay do WAL até o horário desejado.
3. Apontar a API para o novo banco e conferir contagens.
4. Testar mensalmente em staging.

### Atualizar o roteamento (mensal)

1. Criar máquina temporária grande, cobrada por hora.
2. Baixar o arquivo do planeta do OpenStreetMap e gerar os tiles do Valhalla (`build_valhalla_tiles.sh`).
3. Copiar os tiles para um diretório novo no servidor de produção.
4. Trocar o diretório e reiniciar o valhalla de madrugada (horário de menor uso global).
5. Rodar o teste lento e apagar a máquina temporária.

### Atualizar bases de endereço

Overture mensal para todos os países cobertos; CNEFE quando o IBGE publicar nova versão. Carga em tabela nova + troca de partição, sem parar o serviço.

### Fila travada

1. Ver jobs `running` há mais de 10 minutos.
2. Reiniciar o worker.
3. Voltar esses jobs para `queued`:

```sql
UPDATE jobs SET status='queued'
WHERE status='running' AND started_at < now() - interval '10 minutes';
```

### Desligar um país

```sql
UPDATE country_config SET enabled = false WHERE country = 'XX';
```

O cache em memória expira em 5 minutos.

### Gasto inesperado com API paga

Conferir `geocode_log` por país e por dia; reduzir o teto do país; verificar se o cache está gravando.

## 26. Custos

### Fixos iniciais (ordem de grandeza)

- Servidor Hetzner com vCPU dedicada, 32 GB e disco grande (Valhalla do planeta + Postgres com CNEFE e Overture), mais backup.
- Máquina temporária mensal para gerar os tiles do Valhalla (algumas horas).
- Cloudflare R2 (tiles e fotos, sem cobrança de saída de dados).
- Domínio.
- Firebase Auth: gratuito até 50 mil usuários ativos/mês, sem SMS.
- RevenueCat: gratuito até certo faturamento; depois, porcentagem.
- Sentry e monitor de uptime: planos gratuitos.
- Revisão jurídica de privacidade (LGPD + GDPR) antes do lançamento.
- Tradução revisada por nativos dos textos do app e da loja.

### Variáveis

HERE: cerca de US$ 0,88 por mil após a cota gratuita \[confirmar contrato\]. Agrupamento, cache e Overture reduzem as chamadas.

### Por assinatura

15% das lojas, impostos sobre a receita no país da empresa (no Simples, em torno de 6%, conforme anexo e faixa), RevenueCat após o limite gratuito. Impostos sobre venda ao consumidor final recolhidos pelas lojas. Custo de infraestrutura por usuário quase zero.

## 27. Roadmap

| Marco | Conteúdo | Critério de saída |
| --- | --- | --- |
| **M0** Validação e spikes | Conversas com entregadores; CNEFE de uma cidade + cadeia de geocodificação; HERE; Valhalla do planeta (tempo de build, disco); VROOM + Valhalla com 100, 200 e 250 paradas | Problema confirmado com usuários; acerto local medido; RNF-01 medido; números \[calibrar\] atualizados |
| **M1** Fundação | Infra, CI, Postgres, auth, usuários | Login funcionando ponta a ponta em staging |
| **M2** Paradas e geocodificação | Specs 001 e 006; rotas e paradas; importação; agrupamento; Overture carregada | 100 endereços reais do Brasil com ≥ 90% sem revisão; amostras de outros países medidas |
| **M3** Otimização | Spec 002; jobs; trechos | RNF-01 atendido em staging |
| **M4** App básico | Telas 1 a 7; internacionalização | Motorista monta e otimiza uma rota real, nos três idiomas |
| **M5** Execução | Spec 004 (offline); telas 8 a 10; detecção de chegada | Um dia real de entregas sem sinal em parte do trajeto, sem perda de dados |
| **M6** Assinatura e privacidade | Specs 003 e 005; paywall; preços por país; exclusão de conta; revisão jurídica LGPD + GDPR | Compra, renovação e cancelamento testados; documentos jurídicos prontos nos três idiomas |
| **M7** Lançamento | Beta fechado → lojas em todos os países | 20 motoristas usando por 2 semanas no beta |

## 28. Organização do trabalho (desenvolvimento guiado por specs)

### Estrutura do repositório

```
/
├── CLAUDE.md
├── docs/
│   ├── project.md                # este documento
│   ├── constitution.md
│   ├── ideias.md                 # ideias fora do escopo (ex.: gestão de frota)
│   ├── decisions/                # ADR-001 ... ADR-014
│   └── specs/
│       ├── 001-geocoding/        spec.md  plan.md  tasks.md
│       ├── 002-optimization/
│       ├── 003-billing/
│       ├── 004-offline-sync/
│       ├── 005-privacy/
│       ├── 006-stop-input/
│       └── 101-app-route-setup/  # specs do app usam 1xx
├── backend/
└── app/
```

### Constituição (resumo)

1. Custo por usuário perto de zero: nada que cobre por requisição sem cache e interface trocável.
2. Postgres antes de qualquer serviço novo.
3. O app funciona offline durante a rota.
4. Dados gerados pelo usuário são o maior ativo; `user_pin` nunca é sobrescrito.
5. Termos de fornecedores são requisito: origem e validade gravadas em todo dado externo.
6. Funciona em qualquer país e idioma suportado; a qualidade de endereço varia por país.
7. Dados pessoais têm finalidade e prazo; nada vai para logs; a localização do motorista não sai do aparelho.
8. Nenhum texto para o usuário fixo no código; a API fala em códigos, o app traduz.
9. Simplicidade operacional até a métrica pedir mais.
10. Navegação curva a curva não é nossa.

### Ciclo de cada funcionalidade

1. **Spec:** o quê, para quem, critérios de aceite, perguntas em aberto.
2. **Spike**, se houver incerteza técnica.
3. **Plan:** arquivos, tabelas, assinaturas, SQL, contratos, regras de cálculo, testes.
4. **Tasks:** passos pequenos e verificáveis, cada um com testes e critério de pronto.
5. **Implementação:** uma tarefa por vez, testes primeiro.
6. **Revisão:** critérios de aceite conferidos; documento atualizado se algo mudou.

### CLAUDE.md

Contém comandos (instalar, rodar, testar, migrations), estrutura, convenções da seção 10 e as regras de trabalho:

- ler constituição, este documento e a spec/plan/tasks antes de começar;
- uma tarefa por vez, testes primeiro;
- não alterar código fora do escopo; anotar problemas em "Observações";
- parar e perguntar diante de ambiguidade;
- não adicionar dependências que o plan não peça;
- nunca chamar APIs pagas nos testes;
- todo texto novo no app entra nos três arquivos de tradução.

### Specs previstas

| Spec | Conteúdo | Marco |
| --- | --- | --- |
| 001 | Geocodificação | M2 |
| 006 | Entrada de paradas: texto colado, planilha, agrupamento | M2 |
| 002 | Job de otimização, trechos, reotimização | M3 |
| 101 | App: criar rota, revisão de pinos, otimizar, internacionalização | M4 |
| 004 | Sincronização offline (backend + app) | M5 |
| 102 | App: tela de execução e detecção de chegada | M5 |
| 003 | RevenueCat, limites do plano, preços por país | M6 |
| 005 | Privacidade: retenção, exclusão, exportação | M6 |
| 103 | App: paywall e configurações | M6 |

## 29. Riscos e perguntas em aberto

### Riscos

| Risco | Impacto | Mitigação |
| --- | --- | --- |
| Ninguém querer o produto | Projeto sem usuários | Validação com entregadores no M0; beta antes de construir tudo |
| CNEFE ou Overture acertarem menos que o esperado | Mais revisão manual e gasto com HERE | Spikes no M0; cache de pinos; tetos de gasto |
| Termos da HERE diferentes do assumido | Redesenho do cache | Confirmar contrato antes do M2 |
| Gasto com HERE fora do Brasil crescer sem receita | Custo variável | Tetos por país baixos; alertas; interruptor |
| Build mensal do Valhalla do planeta falhar ou demorar | Dados de mapa desatualizados | Máquina temporária; manter tiles anteriores até o novo passar no teste |
| Latência alta fora das Américas | Experiência pior na Europa e Ásia | Otimização é assíncrona; réplica regional se o volume justificar |
| Exigências do GDPR não atendidas | Risco jurídico na UE | Revisão jurídica no M6 |
| Traduções ruins | Avaliações negativas fora do Brasil | Revisão por nativos; ajustes a partir do feedback |
| Agrupamento juntar endereços que deveriam ficar separados | Entrega errada ou confusão | Mostrar o agrupamento na importação; permitir desfazer; acompanhar a métrica |
| Mudanças nas regras das lojas | Atraso no lançamento | Acompanhar diretrizes; preparar declarações cedo |
| Concorrente baixar o preço | Pressão na conversão | Competir em qualidade de endereço, offline e preço local |
| Dependência de um servidor só | Indisponibilidade | Backups testados; RTO de 4 h; separar banco no crescimento |

### Perguntas em aberto

- [ ] A lista numerada de perguntas em aberto não está no texto atual; a seção 13 cita a pergunta 6 (perfis de moto e bicicleta).
