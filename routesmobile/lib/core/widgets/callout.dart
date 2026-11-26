import 'package:flutter/material.dart';

import '../theme/rotas_theme.dart';

enum CalloutVariant { warn, ok, ink }

/// Faixa tocável: selo ou ícone, frase (com parte em negrito) e ação à direita.
/// Ex.: "2 · Endereços para conferir. O pino pode estar fora da porta.  Revisar".
class Callout extends StatelessWidget {
  const Callout({
    super.key,
    required this.message,
    this.title,
    this.count,
    this.icon,
    this.actionLabel,
    this.onTap,
    this.variant = CalloutVariant.warn,
  });

  final String message;

  /// Parte em negrito antes da mensagem.
  final String? title;

  /// Selo numérico à esquerda (tem prioridade sobre [icon]).
  final int? count;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onTap;
  final CalloutVariant variant;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    final (Color bg, Color fg, Color markBg, Color markFg) = switch (variant) {
      CalloutVariant.warn => (c.warnTint, c.onWarnTint, c.warnMark, c.ink),
      CalloutVariant.ok => (c.okTint, c.onOkTint, c.onOkTint, c.okTint),
      CalloutVariant.ink => (c.ink, c.paper, c.accent, c.onAccent),
    };
    Widget? leading;
    if (count != null) {
      leading = Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: markBg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text('$count', style: Mono.s(markFg).copyWith(fontSize: 15)),
      );
    } else if (icon != null) {
      leading = Icon(icon, size: 20, color: fg);
    }

    final body = Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          if (leading != null) ...[leading, const SizedBox(width: 12)],
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  if (title != null)
                    TextSpan(
                      text: '$title ',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  TextSpan(text: message),
                ],
              ),
              style: TextStyle(fontSize: 14.5, height: 1.3, color: fg),
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(width: 10),
            Text(
              actionLabel!,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return body;
    return Semantics(
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: body,
        ),
      ),
    );
  }
}
