import 'package:flutter/material.dart';

import '../theme/rotas_theme.dart';
import 'stop_badge.dart';

/// Cartão da próxima parada (tela de execução, etapa 4).
///
/// Selo laranja + "Próxima parada · 1,4 km · 6 min" + ETA grande; endereço em destaque;
/// etiquetas (complemento, pacotes, janela); linha tracejada; recado do cliente; ações.
/// Funciona nos temas claro e escuro (as cores vêm de RotasColors).
class NextStopCard extends StatelessWidget {
  const NextStopCard({
    super.key,
    required this.sequence,
    required this.caption,
    required this.distanceLine,
    required this.eta,
    required this.etaCaption,
    required this.address,
    this.chips = const [],
    this.note,
    this.actions,
    this.flat = false,
  });

  /// Sem borda nem fundo próprio: dentro da folha da execução.
  final bool flat;

  final int sequence;

  /// "Próxima parada"
  final String caption;

  /// "1,4 km · 6 min"
  final String distanceLine;

  /// "14:22"
  final String eta;

  /// "previsto"
  final String etaCaption;
  final String address;
  final List<Widget> chips;

  /// Recado do cliente, abaixo da linha tracejada.
  final String? note;

  /// Botões (Navegar, Entregue, Não entregue), montados pela tela.
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: flat
          ? const EdgeInsets.symmetric(horizontal: 4)
          : const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: flat
          ? null
          : BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: c.line),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StopBadge(
                number: sequence,
                variant: StopBadgeVariant.current,
                size: StopBadgeSize.card,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '$caption\n'),
                      TextSpan(
                        text: distanceLine,
                        style: TextStyle(
                          color: c.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  style: text.bodySmall,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(eta, style: Mono.l(c.ink).copyWith(fontSize: 26)),
                  Text(
                    etaCaption,
                    style: text.bodySmall?.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(address, style: text.headlineSmall),
          if (chips.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: chips),
          ],
          if (note != null) ...[
            const SizedBox(height: 14),
            CustomPaint(
              painter: _DashedLine(c.line),
              child: const SizedBox(height: 2, width: double.infinity),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.chat_bubble_outline, size: 18, color: c.muted),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    note!,
                    style: text.bodyMedium?.copyWith(color: c.ink2),
                  ),
                ),
              ],
            ),
          ],
          if (actions != null) ...[const SizedBox(height: 16), actions!],
        ],
      ),
    );
  }
}

class _DashedLine extends CustomPainter {
  _DashedLine(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    const dash = 6.0, gap = 5.0;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, 1),
        Offset((x + dash).clamp(0, size.width), 1),
        paint,
      );
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_DashedLine old) => old.color != color;
}
