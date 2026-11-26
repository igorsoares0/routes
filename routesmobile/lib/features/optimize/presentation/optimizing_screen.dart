import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/rotas_theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../l10n/app_localizations.dart';
import '../../routes/data/route_repository.dart';
import '../../routes/presentation/route_controller.dart';

/// Tela 6b do doc §6: otimizando (mockup Otimizando.dc.html).
/// Acompanha o job por polling (doc §15) e permite cancelar.
class OptimizingScreen extends ConsumerStatefulWidget {
  const OptimizingScreen({
    super.key,
    required this.routeId,
    required this.jobId,
    this.pollEvery = const Duration(seconds: 1),
  });

  final String routeId;
  final int jobId;
  final Duration pollEvery;

  @override
  ConsumerState<OptimizingScreen> createState() => _OptimizingScreenState();
}

enum _Phase { working, done, failed }

class _OptimizingScreenState extends ConsumerState<OptimizingScreen>
    with SingleTickerProviderStateMixin {
  late final _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  Timer? _timer;
  _Phase _phase = _Phase.working;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.pollEvery, (_) => _poll());
    _poll();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Sem animação para quem pediu menos movimento no sistema.
    if (MediaQuery.disableAnimationsOf(context)) {
      _anim.value = 1;
    } else if (!_anim.isAnimating && _phase == _Phase.working) {
      _anim.repeat();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _anim.dispose();
    super.dispose();
  }

  Future<void> _poll() async {
    if (_phase != _Phase.working) return;
    String status;
    try {
      status = await ref.read(routeRepositoryProvider).jobStatus(widget.jobId);
    } catch (_) {
      return; // sem sinal por um instante: tenta na próxima
    }
    if (!mounted) return;
    if (status == 'done') {
      _finish(_Phase.done);
      ref.invalidate(routeControllerProvider(widget.routeId));
    } else if (status == 'failed' || status == 'canceled') {
      _finish(_Phase.failed);
    }
  }

  void _finish(_Phase phase) {
    _timer?.cancel();
    _anim
      ..stop()
      ..value = 1;
    setState(() => _phase = phase);
  }

  Future<void> _cancel() async {
    _timer?.cancel();
    try {
      await ref.read(routeRepositoryProvider).cancelJob(widget.jobId);
    } catch (_) {
      // Já terminou ou falhou: tanto faz, voltamos para configurar.
    }
    ref.invalidate(routeControllerProvider(widget.routeId));
    if (mounted) context.pushReplacement('/routes/${widget.routeId}/configure');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final text = Theme.of(context).textTheme;
    final route = ref.watch(routeControllerProvider(widget.routeId)).value;
    final stops = route?.stops.length ?? 0;
    final hasWindows = route?.stops.any((s) => s.hasWindow) ?? false;
    final done = _phase == _Phase.done;

    return PopScope(
      canPop: _phase != _Phase.working,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Center(
                    child: SizedBox(
                      width: 260,
                      height: 260,
                      child: AnimatedBuilder(
                        animation: _anim,
                        builder: (_, _) =>
                            CustomPaint(painter: _RoutePainter(c, _anim.value)),
                      ),
                    ),
                  ),
                ),
                Text(l.optimizingOverline, style: Mono.overline(c.accentText)),
                const SizedBox(height: 6),
                Text(
                  _phase == _Phase.failed
                      ? l.optimizingFailed
                      : l.optimizingTitle(stops),
                  style: text.displaySmall?.copyWith(fontSize: 30),
                ),
                const SizedBox(height: 20),
                _Step(label: l.optimizingStepAddresses, done: true),
                _Step(label: l.optimizingStepTimes, done: done, active: !done),
                if (hasWindows)
                  _Step(
                    label: l.optimizingStepWindows,
                    done: done,
                    active: !done,
                  ),
                const SizedBox(height: 24),
                if (_phase == _Phase.working) ...[
                  Text(
                    l.optimizingHint,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: c.muted),
                  ),
                  const SizedBox(height: 10),
                  SecondaryButton(
                    label: l.optimizingCancel,
                    height: 56,
                    onPressed: _cancel,
                  ),
                ] else if (done)
                  PrimaryButton(
                    label: l.optimizingDone,
                    icon: Icons.arrow_forward,
                    onPressed: () => context.pushReplacement(
                      '/routes/${widget.routeId}/optimized',
                    ),
                  )
                else
                  SecondaryButton(
                    label: l.commonRetry,
                    height: 56,
                    onPressed: () => context.pushReplacement(
                      '/routes/${widget.routeId}/configure',
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.label, required this.done, this.active = false});
  final String label;
  final bool done, active;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? c.ink : null,
              border: done ? null : Border.all(color: c.accent, width: 3),
            ),
            child: done ? Icon(Icons.check, size: 16, color: c.paper) : null,
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

/// Trajeto que se desenha entre a partida e o destino (do mockup).
class _RoutePainter extends CustomPainter {
  _RoutePainter(this.c, this.t);
  final RotasColors c;
  final double t;

  @override
  void paint(Canvas canvas, Size s) {
    final path = Path()
      ..moveTo(s.width * 0.15, s.height * 0.8)
      ..cubicTo(
        s.width * 0.1,
        s.height * 0.45,
        s.width * 0.45,
        s.height * 0.6,
        s.width * 0.5,
        s.height * 0.4,
      ) // fmt: skip
      ..cubicTo(
        s.width * 0.55,
        s.height * 0.2,
        s.width * 0.85,
        s.height * 0.35,
        s.width * 0.85,
        s.height * 0.18,
      ); // fmt: skip
    canvas.drawPath(
      path,
      Paint()
        ..color = c.line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    for (final m in path.computeMetrics()) {
      canvas.drawPath(
        m.extractPath(0, m.length * t),
        Paint()
          ..color = c.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round,
      );
    }
    final start = Offset(s.width * 0.15, s.height * 0.8);
    canvas.drawCircle(start, 11, Paint()..color = c.paper);
    canvas.drawCircle(
      start,
      11,
      Paint()
        ..color = c.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    final end = Rect.fromCenter(
      center: Offset(s.width * 0.85, s.height * 0.18),
      width: 30,
      height: 30,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(end, const Radius.circular(9)),
      Paint()..color = c.ink,
    );
  }

  @override
  bool shouldRepaint(_RoutePainter old) => old.t != t || old.c != c;
}
