import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/location/location_service.dart';
import '../../../core/prefs.dart';
import '../../../core/theme/rotas_theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../l10n/app_localizations.dart';

/// Tela 1b do doc §6: permissão de localização (mockup Permissao.dc.html).
///
/// Aparece uma vez, antes do pedido do sistema, explicando o porquê (doc §19).
/// Devolve o resultado para quem abriu (context.pop) ou segue para "Minhas rotas".
class PermissionScreen extends ConsumerStatefulWidget {
  const PermissionScreen({super.key});

  @override
  ConsumerState<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends ConsumerState<PermissionScreen> {
  bool _busy = false;

  Future<void> _finish(LocationAccess? access) async {
    await ref.read(prefsProvider).setBool(permissionIntroShownKey, true);
    if (!mounted) return;
    if (context.canPop()) {
      context.pop(access);
    } else {
      context.go('/');
    }
  }

  Future<void> _allow() async {
    setState(() => _busy = true);
    final access = await ref.read(locationServiceProvider).request();
    if (mounted) setState(() => _busy = false);
    await _finish(access);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final text = Theme.of(context).textTheme;
    final benefits = [l.permBenefit1, l.permBenefit2, l.permBenefit3];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: SizedBox(
                        height: 210,
                        child: CustomPaint(painter: _PinPainter(c)),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      l.permTitle,
                      style: text.displaySmall?.copyWith(fontSize: 30),
                    ),
                    const SizedBox(height: 20),
                    for (final (i, b) in benefits.indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: c.ink,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text('${i + 1}', style: Mono.s(c.paper)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(b, style: text.bodyLarge)),
                          ],
                        ),
                      ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: c.okTint,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.lock_outline, size: 20, color: c.onOkTint),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l.permPrivacy,
                              style: TextStyle(fontSize: 14, color: c.onOkTint),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: l.permAllow,
                icon: Icons.my_location,
                loading: _busy,
                onPressed: _allow,
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: _busy ? null : () => _finish(null),
                child: Text(l.permNotNow),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ilustração: ruas, posição do motorista com halo e um pino de parada.
class _PinPainter extends CustomPainter {
  _PinPainter(this.c);
  final RotasColors c;

  @override
  void paint(Canvas canvas, Size s) {
    final dark = c.paper.computeLuminance() < 0.2;
    canvas.drawRect(
      Offset.zero & s,
      Paint()..color = dark ? const Color(0xFF1B1915) : const Color(0xFFECE8E0),
    );
    final street = Paint()
      ..color = dark ? const Color(0xFF26231E) : const Color(0xFFF6F3EE)
      ..strokeWidth = 6;
    for (final y in [0.3, 0.7]) {
      canvas.drawLine(
        Offset(0, s.height * y),
        Offset(s.width, s.height * y),
        street,
      );
    }
    for (final x in [0.25, 0.6, 0.85]) {
      canvas.drawLine(
        Offset(s.width * x, 0),
        Offset(s.width * x, s.height),
        street,
      );
    }
    final me = Offset(s.width * 0.42, s.height * 0.55);
    canvas.drawCircle(
      me,
      34,
      Paint()..color = c.driver.withValues(alpha: 0.15),
    );
    canvas.drawCircle(me, 11, Paint()..color = Colors.white);
    canvas.drawCircle(me, 8, Paint()..color = c.driver);
    final stop = Rect.fromCenter(
      center: Offset(s.width * 0.75, s.height * 0.3),
      width: 34,
      height: 34,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(stop, const Radius.circular(10)),
      Paint()..color = c.accent,
    );
  }

  @override
  bool shouldRepaint(_PinPainter old) => old.c != c;
}
