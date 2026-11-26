import 'package:flutter/material.dart';

import '../theme/rotas_theme.dart';

enum InfoChipVariant {
  /// Complemento (apartamento, bloco).
  ink,

  /// Pacotes.
  accent,

  /// Janela de horário, conferir, fora da rota.
  warn,

  /// Concluída, economia.
  ok,
}

/// Etiqueta: o que importa na porta vem grande (guia, regra 4).
/// [compact] = versão de lista (20 dp, raio 6); normal = 34 dp, raio 10.
class InfoChip extends StatelessWidget {
  const InfoChip({
    super.key,
    required this.label,
    this.variant = InfoChipVariant.ink,
    this.compact = false,
    this.icon,
    this.mono = false,
  });

  final String label;
  final InfoChipVariant variant;
  final bool compact;
  final IconData? icon;

  /// Números (horários, janela) em Geist Mono.
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    final (Color bg, Color fg) = switch (variant) {
      InfoChipVariant.ink => (c.ink, c.paper),
      InfoChipVariant.accent => (c.accentTint, c.onAccentTint),
      InfoChipVariant.warn => (c.warnTint, c.onWarnTint),
      InfoChipVariant.ok => (c.okTint, c.onOkTint),
    };
    final fontSize = compact ? 12.0 : 14.5;
    final style = TextStyle(
      fontFamily: mono ? 'GeistMono' : null,
      fontSize: compact && mono ? 11.5 : fontSize,
      fontWeight: FontWeight.w600,
      color: fg,
      height: 1.2,
    );
    return Container(
      height: compact ? 20 : 34,
      padding: EdgeInsets.symmetric(horizontal: compact ? 7 : 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(compact ? 6 : 10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: compact ? 12 : 16, color: fg),
            SizedBox(width: compact ? 4 : 6),
          ],
          Text(label, style: style),
        ],
      ),
    );
  }
}
