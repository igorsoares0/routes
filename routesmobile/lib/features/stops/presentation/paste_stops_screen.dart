import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/rotas_theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../l10n/app_localizations.dart';

/// Tela 3b do doc §6: colar lista (mockup ColarLista.dc.html).
/// Devolve as linhas para a tela da rota, que adiciona e mostra o resumo do agrupamento.
class PasteStopsScreen extends StatefulWidget {
  const PasteStopsScreen({super.key});

  @override
  State<PasteStopsScreen> createState() => _PasteStopsScreenState();
}

class _PasteStopsScreenState extends State<PasteStopsScreen> {
  final _text = TextEditingController();

  List<String> get _lines => _text.text
      .split('\n')
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final count = _lines.length;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 12, 0),
              child: Row(
                children: [
                  IconButton(
                    tooltip: l.commonBack,
                    icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                    onPressed: () => context.pop(),
                  ),
                  Expanded(
                    child: Text(
                      l.pasteTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(44, 44),
                    ),
                    onPressed: count == 0 ? null : _text.clear,
                    child: Text(l.pasteClear),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
                    child: Text(
                      l.pasteHelp,
                      style: TextStyle(
                        fontSize: 14.5,
                        height: 1.4,
                        color: c.ink2,
                      ),
                    ),
                  ),
                  TextField(
                    controller: _text,
                    autofocus: true,
                    minLines: 10,
                    maxLines: 18,
                    keyboardType: TextInputType.multiline,
                    style: TextStyle(
                      fontFamily: 'GeistMono',
                      fontSize: 13.5,
                      height: 1.75,
                      color: c.ink,
                    ),
                    decoration: InputDecoration(
                      labelText: l.pasteFieldLabel,
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                      hintText: l.pasteHint,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: c.ink, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      l.pasteLines(count),
                      style: Mono.s(c.muted).copyWith(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: PrimaryButton(
                label: l.pasteAdd(count),
                onPressed: count == 0 ? null : () => context.pop(_lines),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
