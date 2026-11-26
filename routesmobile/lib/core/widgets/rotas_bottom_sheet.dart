import 'package:flutter/material.dart';

import '../theme/rotas_theme.dart';

/// Folha sobre o mapa: raio 26 no topo, alça 40×5, sombra 0 −6 24 a 12% de ink.
///
/// - [RotasBottomSheet]: fixa (o conteúdo decide a altura).
/// - [RotasBottomSheet.draggable]: arrastável; [builder] recebe o ScrollController da folha.
class RotasBottomSheet extends StatelessWidget {
  const RotasBottomSheet({super.key, required this.child})
    : builder = null,
      initialSize = 0,
      minSize = 0,
      maxSize = 0;

  const RotasBottomSheet.draggable({
    super.key,
    required this.builder,
    this.initialSize = 0.5,
    this.minSize = 0.2,
    this.maxSize = 0.92,
  }) : child = null;

  final Widget? child;
  final Widget Function(BuildContext, ScrollController)? builder;
  final double initialSize, minSize, maxSize;

  @override
  Widget build(BuildContext context) {
    if (builder == null) return _Surface(child: child!);
    return DraggableScrollableSheet(
      initialChildSize: initialSize,
      minChildSize: minSize,
      maxChildSize: maxSize,
      builder: (context, scroll) =>
          _Surface(expand: true, child: builder!(context, scroll)),
    );
  }
}

class _Surface extends StatelessWidget {
  const _Surface({required this.child, this.expand = false});

  final Widget child;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [
          BoxShadow(
            color: c.ink.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: c.fieldBorder,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          if (expand) Expanded(child: child) else child,
        ],
      ),
    );
  }
}
