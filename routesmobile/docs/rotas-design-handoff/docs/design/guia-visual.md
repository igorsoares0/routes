# Rotas — guia visual

Fonte: canvas "Rotas — app do entregador" (claude.ai). Medidas em px do mockup (largura 390) = dp no Flutter.
O código do tema está em `lib/core/theme/rotas_theme.dart`.

## Regras de UX

1. **Uma mão, polegar embaixo.** A ação principal da tela fica no rodapé, em largura total.
2. **Uma ação laranja por tela.** O laranja marca o próximo passo; o resto é preto, branco ou contorno.
3. **Números em mono.** Horário, km, contagem e número da parada usam Geist Mono com algarismos tabulares.
4. **O que importa na porta vem grande.** Apartamento, pacotes e janela de horário são etiquetas, nunca texto corrido.
5. **Nada espera a rede.** Toda ação confirma na hora; a sincronização pendente aparece discreta, nunca bloqueia.

## Cores

### Tema claro (padrão)

| Token | Hex | Uso | Contraste |
| --- | --- | --- | --- |
| `paper` | #F5F2EC | Fundo das telas | — |
| `surface` | #FFFFFF | Cartões, folhas inferiores, campos | — |
| `ink` | #16140F | Texto principal, botão Navegar, etiquetas de parada | 16,5:1 no paper |
| `ink-2` | #4A463E | Texto secundário forte, ações terciárias | 9,4:1 no surface |
| `muted` | #6E685D | Legendas, metadados | 4,9:1 no paper |
| `line` | #E8E3D9 | Borda de cartão | — |
| `divider` | #EFEBE3 | Divisória entre linhas de lista | — |
| `field-border` | #DDD7CB | Botão de contorno, campo inativo | — |
| `accent` | #F04A0C | Botão principal, parada atual, rota no mapa | branco sobre ele: 3,7:1 |
| `accent-text` | #B83607 | Links e texto laranja sobre branco | 5,9:1 |
| `accent-tint` / `accent-on-tint` | #FFE9DF / #9A2E05 | Chip de pacotes | 6,5:1 |
| `warn-tint` / `warn-on-tint` | #FFF1D6 / #6B4100 | Revisar, janela de horário, fora da rota | 7,9:1 |
| `warn-mark` | #F2B544 | Selo numérico de alerta | — |
| `ok-tint` / `ok-on-tint` | #E3F2E8 / #17663C | Concluída, economia de km | 6,0:1 |
| `danger` | #B42318 | Excluir conta | 6,6:1 |
| `driver` | #1F5FD1 | Posição do motorista no mapa | — |

**Regra do laranja:** branco sobre `accent` dá 3,7:1, só serve para texto grande. Botões laranja: mínimo 18 sp, peso 600+. Abaixo disso (segmentos, chips), use fundo `ink`.

### Tema escuro (execução à noite)

| Token | Hex | Uso |
| --- | --- | --- |
| `paper` | #171511 | Fundo |
| `map-land` | #1B1915 | Fundo do mapa |
| `surface` | #1F1D18 | Cartão da próxima parada |
| `surface-2` | #24211C | Botões flutuantes sobre o mapa |
| `line` | #36322B | Bordas |
| `ink` | #F3EFE7 | Texto principal, botão Navegar invertido |
| `muted` | #A8A196 | Legendas |
| `accent` | #FF5A1F | Botão Entregue, parada atual (texto #16140F sobre ele) |
| `accent-tint` / `accent-on-tint` | #3A2116 / #FFB08F | Chip de pacotes |
| `warn-tint` / `warn-on-tint` | #33280F / #F2C66D | Janela de horário |
| `driver` | #5B8DEF | Posição do motorista |

## Tipografia

Geist (texto) e Geist Mono (números), licença OFL. Empacotar em `assets/fonts` (o app precisa funcionar offline).

| Estilo | Família | sp | Peso | Altura | Espaçamento | Onde |
| --- | --- | --- | --- | --- | --- | --- |
| display | Geist | 34 | 600 | 1,05 | −0,035 em | Títulos de tela |
| headline | Geist | 27 | 600 | 1,10 | −0,03 em | Endereço da próxima parada |
| title | Geist | 22 | 600 | 1,20 | −0,02 em | Barra superior |
| button | Geist | 19 | 600 | 1,0 | 0 | Botão principal |
| body-strong | Geist | 15,5–16 | 600 | 1,30 | 0 | Endereço em lista |
| body | Geist | 15 | 400 | 1,45 | 0 | Textos explicativos |
| caption | Geist | 13–13,5 | 400 | 1,35 | 0 | Bairro, metadados |
| overline | Geist Mono | 12 | 500 | 1,0 | +0,08 em, maiúsculas | EM ANDAMENTO |
| num-xl | Geist Mono | 88–96 | 600 | 0,85 | −0,06 em | Resumo, paywall |
| num-l | Geist Mono | 22–26 | 600 | 1,0 | −0,02 em | Horário previsto, totais |
| num-s | Geist Mono | 12–15 | 600 | 1,0 | 0 | Número da parada, ETA em lista |

O mockup usa peso 650 em títulos; no Flutter use 600.

## Espaçamento, cantos e toque

Margem lateral: 16 dp (cartões), 20 dp (texto solto). Escala: 4 · 6 · 8 · 10 · 12 · 14 · 16 · 20 · 24.

| Elemento | Altura (dp) | Raio (dp) | Observação |
| --- | --- | --- | --- |
| Botão principal (rodapé) | 62 | 18 | Largura total, margem 16, 24 do fundo |
| Entregue / Não entregue | 66 | 18 | Entregue = 1,35× a largura do outro |
| Navegar | 58 | 17 | Preto, largura total |
| Secundário / contorno | 48–56 | 13–16 | Borda 1,5 `field-border` |
| Ação terciária (texto) | 44 | — | Pular, Reotimizar, Encerrar dia |
| Campo de busca | 56 | 16 | Borda 1,5 `ink` em foco |
| Linha de lista | 56–64 | — | Divisória 1 `divider` |
| Botão de ícone | 44×44 | 22 | Sempre com Semantics label |
| Cartão | — | 16–18 | Borda 1 `line`, sem sombra |
| Folha inferior | — | 26 (topo) | Sombra 0 −6 24, 12% de `ink` |
| Chip | 34 | 10 | Em lista: 20 de altura, raio 6 |
| Etiqueta de parada | 30 / 52 | 9 / 15 | Lista / cartão da próxima |

Nada tocável abaixo de 44 dp (RNF-16 pede 48 nos botões principais). Sombra só em quem flutua sobre o mapa.

## Componentes

| Widget | O que é | Variantes |
| --- | --- | --- |
| `PrimaryButton` | Botão laranja de rodapé, 19 sp, ícone opcional à direita | normal, carregando, desabilitado |
| `SecondaryButton` | Contorno ou preto sólido | outline, ink |
| `StopBadge` | Quadrado com número em mono | ink (pendente), accent (atual), contorno (falhou), cinza (entregue) |
| `InfoChip` | Etiqueta de 34 dp | ink (complemento), accent-tint (pacotes), warn-tint (janela) |
| `NextStopCard` | Selo + ETA, endereço, chips, linha tracejada, observação, ações | claro, escuro |
| `RotasBottomSheet` | Folha sobre o mapa, raio 26, alça 40×5 | fixa, arrastável |
| `Callout` | Faixa tocável: selo/ícone, frase, ação à direita | warn, ok, ink |
| `StopListTile` | Marcador, endereço, bairro + chips, ação | rascunho, revisar, localizando, otimizada |

Linha tracejada do cartão: borda superior 2 dp tracejada em `line`, separa endereço (acima) do recado do cliente (abaixo).
Progresso no plano grátis: 15 segmentos. Resumo: 1 segmento por parada, falhas em branco.

## Mapa (estilo MapLibre)

| Camada | Claro | Escuro |
| --- | --- | --- |
| Terra | #ECE8E0 | #1B1915 |
| Ruas locais | #F6F3EE, 5 px | #26231E, 5 px |
| Avenidas | #FFFFFF, 14–15 px | #302C26, 14–15 px |
| Parques | #D6E3D0 | #1F2A1E |
| Água | #CFDCE5 | #17202A |
| Rótulos | #8F897D, 10 sp, maiúsculas | #6F695E |

Rota: trecho atual `accent` 6 px sobre contorno da cor da terra de 10 px; próximos trechos #9C958A 4 px tracejado 2/8; trechos feitos não aparecem.

| Parada | Forma | Cor |
| --- | --- | --- |
| Atual | Quadrado 38 dp, número 15 sp | `accent`, borda branca 3 |
| Pendente | Quadrado 22–26 dp | `ink` com borda branca (mapa geral) ou branco com borda `ink` (execução) |
| Entregue | Círculo 6 dp | #B5AEA1 (escuro #4A453D) |
| Falhou | Círculo 6 dp com anel | borda `ink` |
| Revisar | Pino 48 dp | `accent` + círculo tracejado de incerteza |

Selos gerados como imagens (`addImage`) por status/tamanho; número no text-field.
Motorista: ponto `driver` 8 dp, borda branca 3, halo 15 dp a 15%, cone de direção a 18%.
