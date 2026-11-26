import 'package:flutter/material.dart';

import '../theme/rotas_theme.dart';
import 'stop_badge.dart';

enum StopTileVariant {
  /// Parada já localizada, antes de otimizar: ponto preto.
  draft,

  /// Posição incerta: anel âmbar e fundo levemente amarelado.
  review,

  /// Ainda sendo localizada: ponto tracejado, texto apagado.
  locating,

  /// Rota otimizada: selo com número e horário previsto à direita.
  optimized,
}

/// Linha de parada: marcador, endereço, bairro + etiquetas, ação.
class StopListTile extends StatelessWidget {
  const StopListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.chips = const [],
    this.variant = StopTileVariant.draft,
    this.sequence,
    this.eta,
    this.onTap,
    this.onRemove,
    this.removeTooltip,
    this.showDivider = true,
  });

  final String title;
  final String? subtitle;
  final List<Widget> chips;
  final StopTileVariant variant;

  /// Número da parada (variante optimized).
  final int? sequence;

  /// Horário previsto já formatado, ex.: "13:42" (variante optimized).
  final String? eta;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  /// Texto acessível do botão de remover (obrigatório se [onRemove] existir).
  final String? removeTooltip;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    final text = Theme.of(context).textTheme;
    final review = variant == StopTileVariant.review;
    final locating = variant == StopTileVariant.locating;

    final marker = switch (variant) {
      StopTileVariant.optimized => StopBadge(number: sequence ?? 0),
      StopTileVariant.review => Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: c.warnMark, width: 3),
        ),
      ),
      StopTileVariant.locating => SizedBox(
        width: 12,
        height: 12,
        child: CircularProgressIndicator(strokeWidth: 1.6, color: c.muted),
      ),
      StopTileVariant.draft => Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(shape: BoxShape.circle, color: c.ink),
      ),
    };

    final subtitleStyle = text.bodySmall?.copyWith(
      color: review ? c.onWarnTint : c.muted,
    );

    return Material(
      color: review ? c.warnTint.withValues(alpha: 0.45) : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: EdgeInsets.fromLTRB(
            variant == StopTileVariant.optimized ? 20 : 14,
            10,
            onRemove != null ? 4 : 20,
            10,
          ),
          decoration: BoxDecoration(
            border: showDivider
                ? Border(bottom: BorderSide(color: c.divider))
                : null,
          ),
          child: Row(
            children: [
              SizedBox(
                width: variant == StopTileVariant.optimized ? 30 : 14,
                child: Center(child: marker),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: locating
                          ? text.bodyMedium?.copyWith(color: c.muted)
                          : text.titleMedium?.copyWith(fontSize: 15.5),
                    ),
                    if (subtitle != null || chips.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (subtitle != null)
                            Text(subtitle!, style: subtitleStyle),
                          ...chips,
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (eta != null) ...[
                const SizedBox(width: 8),
                Text(eta!, style: Mono.s(c.ink).copyWith(fontSize: 15)),
              ],
              if (onRemove != null)
                IconButton(
                  tooltip: removeTooltip,
                  onPressed: onRemove,
                  constraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 44,
                  ),
                  icon: Icon(Icons.close, size: 20, color: c.muted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
