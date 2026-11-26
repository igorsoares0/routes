# Como colocar no repo

1. Copie `docs/design/` e `lib/core/theme/rotas_theme.dart` para a raiz do seu repo, nos mesmos caminhos.
2. Baixe Geist e Geist Mono (Google Fonts) e coloque os .ttf em `app/assets/fonts/` (ajuste o caminho se o Flutter estiver em outra pasta).
3. Acrescente ao CLAUDE.md o bloco "Design" abaixo.
4. Abra o Claude Code na raiz do repo e cole o prompt da fase 1. Só passe para a fase seguinte depois de revisar a anterior.

---

## Bloco para o CLAUDE.md

```md
## Design
- Referência visual: docs/design/README.md (mapa tela → arquivo → spec) e docs/design/guia-visual.md.
- Mockups em docs/design/telas/*.dc.html: leia o HTML para layout e medidas (px do mockup = dp).
- Tema: lib/core/theme/rotas_theme.dart. Use RotasColors, Mono e o TextTheme; nunca hex soltos nos widgets.
- Textos dos mockups são exemplos em pt: toda string vai para os ARB (pt, en, es).
- Se mockup e documento-mãe divergirem, vale o documento-mãe; anote em "Observações".
```

---

## Prompt — fase 1: tema e componentes

```
Leia CLAUDE.md, docs/design/README.md e docs/design/guia-visual.md.

Tarefa: preparar a base visual do app Flutter, sem telas ainda.

1. Mova lib/core/theme/rotas_theme.dart para o lugar certo da estrutura do app (se o app estiver em outra pasta), registre as fontes Geist e GeistMono no pubspec.yaml (os .ttf já estão em assets/fonts) e aplique buildRotasTheme(Brightness.light/dark) no MaterialApp.
2. Rode flutter analyze e corrija o que o tema acusar para a versão do Flutter do projeto.
3. Crie em lib/core/widgets/ os 8 componentes da seção "Componentes" do guia: PrimaryButton, SecondaryButton, StopBadge, InfoChip, NextStopCard, RotasBottomSheet, Callout, StopListTile. Para medidas e estados, consulte os mockups em docs/design/telas/ (Execucao.dc.html para NextStopCard, NovaRota.dc.html e RotaOtimizada.dc.html para StopListTile).
4. Uma tela de debug (só no flavor dev) mostrando todos os componentes em todas as variantes, nos temas claro e escuro.
5. Testes de widget para cada componente, incluindo área de toque mínima de 44 dp.

Nada de texto fixo: os componentes recebem as strings por parâmetro.
Pare e me pergunte se algo do guia não fizer sentido com a estrutura atual do repo.
```

## Prompt — fase 2: telas da spec 101

```
Leia CLAUDE.md, docs/design/README.md e a spec 101.

Implemente as telas marcadas com spec 101 na tabela de docs/design/README.md, uma por vez, na ordem da tabela, usando os componentes de lib/core/widgets/ e o tema.
Para cada tela: leia o .dc.html correspondente, reproduza layout e hierarquia, coloque todos os textos nos ARB (pt, en, es), ligue aos providers/repositórios que a spec define (use fakes onde o backend ainda não existir) e escreva um teste de widget nos três idiomas.
O mapa é MapLibre com o estilo da seção "Mapa" do guia, não o SVG do mockup.
Ao fim de cada tela, me mostre o que mudou e espere meu ok antes da próxima.
```

## Prompt — fase 3: specs 102 e 103

```
Mesmo processo da fase 2, agora para as telas das specs 102 (Execução, Execução escura, Comprovante, Resumo) e 103 (Paywall, Configurações).
Na Execução: o tema escuro segue a configuração do sistema; o aviso "Chegou?" usa o arrival_detector (RF-47); toda ação grava no drift/outbox e nunca espera a rede.
```
