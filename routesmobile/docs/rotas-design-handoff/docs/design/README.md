# Design do app — referência para implementação

Esta pasta é a referência visual das telas do app (Flutter). O documento-mãe do projeto continua valendo para regras de negócio; aqui está só o **como fica na tela**.

- `guia-visual.md` — cores, tipografia, medidas, componentes e estilo do mapa.
- `telas/*.dc.html` — mockups das telas, um arquivo por tela (390×844). São HTML com estilos inline: leia o código para extrair layout, textos, espaçamentos e cores. Não abrem sozinhos no navegador (dependem de um runtime que não está aqui); a versão navegável fica no canvas do claude.ai.
- `../../lib/core/theme/rotas_theme.dart` — tema Flutter (claro e escuro) já com os tokens.

## Mapa tela → arquivo

| # (doc §6) | Tela | Arquivo | Spec |
| --- | --- | --- | --- |
| 1 | Login | `Main.dc.html` | 101 |
| 1b | Permissão de localização | `Permissao.dc.html` | 101 |
| 2 | Minhas rotas | `Rotas.dc.html` | 101 |
| 2b | Minhas rotas — vazia | `RotasVazia.dc.html` | 101 |
| 3 | Nova rota / editar paradas | `NovaRota.dc.html` | 101 |
| 3b | Colar lista | `ColarLista.dc.html` | 101 |
| 4 | Importar planilha | `Importar.dc.html` | 101 |
| 5 | Revisão de pinos | `Revisao.dc.html` | 101 |
| 6 | Configurar e otimizar | `Configurar.dc.html` | 101 |
| 6b | Otimizando | `Otimizando.dc.html` | 101 |
| 7 | Rota otimizada | `RotaOtimizada.dc.html` | 101 |
| 7b | Paradas fora da rota | `NaoEncaixadas.dc.html` | 101 |
| 8 | Execução | `Execucao.dc.html` | 102 |
| 8b | Execução — modo escuro | `ExecucaoNoite.dc.html` | 102 |
| 9 | Comprovante | `Comprovante.dc.html` | 102 |
| 10 | Resumo do dia | `Resumo.dc.html` | 102 |
| 11 | Paywall | `Paywall.dc.html` | 103 |
| 12 | Configurações | `Ajustes.dc.html` | 103 |

## Fluxo

Login → Permissão → Minhas rotas → Nova rota (digitar / Colar lista / Planilha) → Revisão de pinos → Configurar → Otimizando → Rota otimizada (→ Fora da rota) → Execução ⇄ Comprovante → Resumo → Minhas rotas.
Paywall abre a partir do contador de paradas ou de `plan_limit_*`. Configurações a partir do avatar.

## Regras ao implementar a partir dos mockups

- **Textos:** os mockups estão em português com dados de exemplo (endereços de São Paulo, "Carlos"). Nenhum texto vai fixo no código: tudo entra nos ARB pt/en/es. Dados de exemplo não viram strings.
- **Valores:** use os tokens de `RotasColors`, `Mono` e o `TextTheme`; não copie hex soltos dos mockups para os widgets.
- **Componentes primeiro:** os 8 widgets do guia (`PrimaryButton`, `StopBadge`, `NextStopCard`…) antes das telas.
- **Mapa:** os mockups desenham o mapa em SVG só como ilustração. No app ele é MapLibre com o estilo do guia.
- **Acessibilidade:** botões de ícone com `Semantics`/`tooltip`; área de toque ≥ 44 dp (48 nos principais).
- **Dúvida entre mockup e documento-mãe:** o documento-mãe vence; anote a divergência.
