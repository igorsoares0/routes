import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/rotas_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../routes/domain/route_detail.dart';
import '../data/suggest_repository.dart';

/// Campo de endereço com autocompletar (RF-11).
///
/// - Espera o motorista parar de digitar ([debounce]) antes de consultar.
/// - Rua escolhida: preenche o campo e espera o número.
/// - Endereço completo escolhido: [onPicked] (a parada entra já localizada).
/// - "Enter" sem escolher: [onSubmitted] com o texto (geocodificação normal).
class AddressField extends ConsumerStatefulWidget {
  const AddressField({
    super.key,
    required this.onPicked,
    required this.onSubmitted,
    this.near,
    this.label,
    this.hint,
    this.initialText,
    this.autofocus = false,
    this.debounce = const Duration(milliseconds: 400),
    this.inputDecoration,
  });

  final ValueChanged<AddressSuggestion> onPicked;
  final ValueChanged<String> onSubmitted;

  /// Onde a rota acontece (partida ou posição do celular): escolhe a cidade das sugestões.
  final LonLat? near;
  final String? label, hint, initialText;
  final bool autofocus;
  final Duration debounce;
  final InputDecoration? inputDecoration;

  @override
  ConsumerState<AddressField> createState() => _AddressFieldState();
}

class _AddressFieldState extends ConsumerState<AddressField> {
  late final _text = TextEditingController(text: widget.initialText ?? '');
  final _focus = FocusNode();
  Timer? _timer;
  int _seq = 0; // respostas atrasadas de buscas antigas são ignoradas
  List<AddressSuggestion> _items = [];
  String _lastQuery = '';

  @override
  void dispose() {
    _timer?.cancel();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _changed(String value) {
    _timer?.cancel();
    final q = value.trim();
    if (q.length < 2) {
      setState(() => _items = []);
      return;
    }
    _timer = Timer(widget.debounce, () => _fetch(q));
  }

  Future<void> _fetch(String q) async {
    if (q == _lastQuery) return;
    _lastQuery = q;
    final seq = ++_seq;
    try {
      final items = await ref
          .read(suggestRepositoryProvider)
          .suggest(q, near: widget.near);
      if (mounted && seq == _seq) setState(() => _items = items);
    } catch (_) {
      // Sem sugestão (sem sinal, API fora): o campo segue como texto livre.
      if (mounted && seq == _seq) setState(() => _items = []);
    }
  }

  void _pick(AddressSuggestion s) {
    if (s.isStreet || s.location == null) {
      _text
        ..text = s.text
        ..selection = TextSelection.collapsed(offset: s.text.length);
      _focus.requestFocus();
      setState(() => _items = []);
      _changed(s.text);
      return;
    }
    _timer?.cancel();
    _text.clear();
    _lastQuery = '';
    setState(() => _items = []);
    widget.onPicked(s);
  }

  void _submit(String value) {
    final text = value.trim();
    if (text.isEmpty) return;
    _timer?.cancel();
    _text.clear();
    _lastQuery = '';
    setState(() => _items = []);
    widget.onSubmitted(text);
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _text,
          focusNode: _focus,
          autofocus: widget.autofocus,
          textInputAction: TextInputAction.done,
          onChanged: _changed,
          onSubmitted: _submit,
          style: const TextStyle(fontSize: 16.5),
          decoration: (widget.inputDecoration ?? const InputDecoration())
              .copyWith(
                labelText: widget.label,
                hintText: widget.hint,
                floatingLabelBehavior: FloatingLabelBehavior.never,
              ),
        ),
        if (_items.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 6),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.line),
              boxShadow: [
                BoxShadow(
                  color: c.ink.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                for (final (i, s) in _items.indexed)
                  _SuggestionTile(
                    s: s,
                    last: i == _items.length - 1,
                    onTap: () => _pick(s),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({
    required this.s,
    required this.last,
    required this.onTap,
  });

  final AddressSuggestion s;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final where = [
      if (s.district != null) s.district!,
      if (s.city != null) s.city!,
    ].join(' · ');
    final (String? badge, Color badgeColor) = switch (s.numberStatus) {
      'exact' => (l.suggestExact, c.onOkTint),
      'approx' => (l.suggestApprox, c.onWarnTint),
      _ => (s.isStreet ? l.suggestStreet : null, c.muted),
    };
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          border: last ? null : Border(bottom: BorderSide(color: c.divider)),
        ),
        child: Row(
          children: [
            Icon(
              s.isStreet ? Icons.add_road : Icons.place_outlined,
              size: 20,
              color: c.muted,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.label,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (where.isNotEmpty || badge != null)
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: where),
                          if (badge != null) ...[
                            if (where.isNotEmpty) const TextSpan(text: ' · '),
                            TextSpan(
                              text: badge,
                              style: TextStyle(
                                color: badgeColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                      style: TextStyle(fontSize: 13, color: c.muted),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
