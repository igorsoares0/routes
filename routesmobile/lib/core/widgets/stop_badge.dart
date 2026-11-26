import 'package:flutter/material.dart';

import '../theme/rotas_theme.dart';

enum StopBadgeVariant { pending, current, failed, delivered }

enum StopBadgeSize {
  /// 30 dp, raio 9: listas.
  list,

  /// 52 dp, raio 15: cartão da próxima parada.
  card,
}

/// Quadrado com o número da parada em mono.
class StopBadge extends StatelessWidget {
  const StopBadge({
    super.key,
    required this.number,
    this.variant = StopBadgeVariant.pending,
    this.size = StopBadgeSize.list,
  });

  final int number;
  final StopBadgeVariant variant;
  final StopBadgeSize size;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    final big = size == StopBadgeSize.card;
    final side = big ? 52.0 : 30.0;
    final (Color bg, Color fg, Color? border) = switch (variant) {
      StopBadgeVariant.pending => (c.ink, c.paper, null),
      StopBadgeVariant.current => (c.accent, c.onAccent, null),
      StopBadgeVariant.failed => (c.surface, c.ink, c.ink),
      StopBadgeVariant.delivered => (c.line, c.muted, null),
    };
    final style = big
        ? Mono.l(fg).copyWith(fontSize: 22)
        : Mono.s(fg).copyWith(fontSize: 13);
    return Container(
      width: side,
      height: side,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(big ? 15 : 9),
        border: border != null ? Border.all(color: border, width: 1.5) : null,
      ),
      child: Text('$number', style: style),
    );
  }
}
