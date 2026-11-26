import 'package:flutter/material.dart';

import '../theme/rotas_theme.dart';

/// Botão laranja de rodapé: a única ação laranja da tela (guia: "uma ação laranja por tela").
/// 62 dp de altura, 19 sp, ícone opcional à direita.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.loadingLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;

  /// Texto durante o carregamento (ex.: "Otimizando… 4s"). Sem ele, mantém o rótulo.
  final String? loadingLabel;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    return Semantics(
      button: true,
      enabled: onPressed != null && !loading,
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(62),
          disabledBackgroundColor: loading ? c.accent : c.fieldBorder,
          disabledForegroundColor: loading ? c.onAccent : c.muted,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading) ...[
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: c.onAccent,
                ),
              ),
              const SizedBox(width: 12),
            ],
            Flexible(
              child: Text(
                loading ? (loadingLabel ?? label) : label,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (icon != null && !loading) ...[
              const SizedBox(width: 10),
              Icon(icon, size: 20),
            ],
          ],
        ),
      ),
    );
  }
}

enum SecondaryVariant { outline, ink }

/// Botão secundário: contorno (padrão) ou preto sólido (ex.: Navegar).
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = SecondaryVariant.outline,
    this.height = 52,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final SecondaryVariant variant;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    );
    final size = Size.fromHeight(height < 48 ? 48 : height);
    if (variant == SecondaryVariant.ink) {
      return FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: c.ink,
          foregroundColor: c.paper,
          minimumSize: size,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(height >= 58 ? 17 : 14),
          ),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        child: child,
      );
    }
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: size,
        backgroundColor: c.surface,
      ),
      child: child,
    );
  }
}
