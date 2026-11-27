import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format/clock.dart';
import '../../../core/format/units.dart';
import '../../../core/location/geo.dart';
import '../../../core/location/location_service.dart';
import '../../../core/map/route_map_view.dart';
import '../../../core/nav/navigation.dart';
import '../../../core/theme/rotas_theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/info_chip.dart';
import '../../../core/widgets/next_stop_card.dart';
import '../../../core/widgets/stop_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../paywall/presentation/plan_limit.dart';
import '../../routes/domain/route_detail.dart';
import '../../settings/presentation/me_controller.dart';
import '../data/run_repository.dart';
import 'run_controller.dart';
import 'summary_view.dart';

/// Tela 8 do doc §6: execução da rota (mockups Execucao e ExecucaoNoite).
///
/// Tudo o que o motorista toca grava no celular na hora (funciona sem sinal); a fila
/// envia quando houver conexão. O tema escuro segue o do celular.
class RunScreen extends ConsumerStatefulWidget {
  const RunScreen({super.key, required this.routeId});

  final String routeId;

  @override
  ConsumerState<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends ConsumerState<RunScreen> {
  bool _busy = false;

  // "Parada 3 entregue · Desfazer": no alto, sobre o mapa, para não cobrir os botões.
  ({String text, Stop stop})? _undo;
  Timer? _undoTimer;

  @override
  void dispose() {
    _undoTimer?.cancel();
    super.dispose();
  }

  void _showUndo(String text, Stop stop) {
    _undoTimer?.cancel();
    setState(() => _undo = (text: text, stop: stop));
    _undoTimer = Timer(const Duration(seconds: 6), () {
      if (mounted) setState(() => _undo = null);
    });
  }

  void _undoNow() {
    final u = _undo;
    if (u == null) return;
    _undoTimer?.cancel();
    setState(() => _undo = null);
    _actions.complete(_id, u.stop.id, 'pending');
  }

  String get _id => widget.routeId;
  RunActions get _actions => ref.read(runActionsProvider);

  @override
  void initState() {
    super.initState();
    // Aberta direto (lista, outro dia): garante a cópia no celular.
    final repo = ref.read(runRepositoryProvider);
    repo.local(_id).then((r) {
      if (r == null) repo.download(_id);
    });
  }

  void _snack(String text) {
    final m = ScaffoldMessenger.of(context);
    m.hideCurrentSnackBar();
    m.showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _complete(Stop stop, String status, {String? reason}) async {
    final l = AppLocalizations.of(context);
    await _actions.complete(_id, stop.id, status, failureReason: reason);
    if (!mounted) return;
    final n = stop.sequence ?? 0;
    _showUndo(switch (status) {
      'delivered' => l.runDoneDelivered(n),
      'failed' => l.runDoneFailed(n),
      _ => l.runDoneSkipped(n),
    }, stop);
  }

  /// Entregue: abre o comprovante, a menos que o motorista tenha desligado nos Ajustes.
  Future<void> _delivered(Stop stop) async {
    if (!ref.read(proofOnDeliveryProvider)) return _complete(stop, 'delivered');
    await _proof(stop, failed: false);
  }

  /// Não entregue: sempre pelo comprovante (precisa do motivo).
  Future<void> _notDelivered(Stop stop) => _proof(stop, failed: true);

  Future<void> _proof(Stop stop, {required bool failed}) async {
    final l = AppLocalizations.of(context);
    final ok = await context.push<bool>(
      '/routes/$_id/run/proof/${stop.id}${failed ? '?failed=1' : ''}',
    );
    if (ok == true && mounted) {
      final n = stop.sequence ?? 0;
      _showUndo(failed ? l.runDoneFailed(n) : l.runDoneDelivered(n), stop);
    }
  }

  Future<void> _navigate(Stop stop) async {
    final l = AppLocalizations.of(context);
    final p = stop.location;
    if (p == null) return;
    final app = await ref.read(navAppProvider.future);
    final ok = await ref.read(navigationProvider).open(app, p);
    if (!ok && mounted) _snack(l.runNavigateFailed);
  }

  Future<void> _reoptimize() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final here =
          ref.read(runPositionProvider).value ??
          await ref.read(locationServiceProvider).current();
      if (here == null) {
        _snack(l.runNoLocation);
        return;
      }
      final result = await _actions.reoptimize(_id, here);
      if (!mounted) return;
      switch (result) {
        case ReoptimizeResult.done:
          break;
        case ReoptimizeResult.offline:
          _snack(l.runReoptimizeOffline);
        case ReoptimizeResult.failed:
          _snack(l.runReoptimizeFailed);
        case ReoptimizeResult.planLimit:
          if (await openPaywall(context, reason: 'optimizations') && mounted) {
            await _reoptimize(); // virou Pro: reotimiza agora
          }
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _finish(RouteDetail route) async {
    final l = AppLocalizations.of(context);
    final left = route.ordered.where((s) => s.isPending).length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.runFinishTitle),
        content: Text(l.runFinishBody(left)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.runFinishConfirm),
          ),
        ],
      ),
    );
    if (ok == true) await _actions.finish(_id);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final route = ref.watch(runRouteProvider(_id));

    return Scaffold(
      backgroundColor: c.paper,
      body: switch (route) {
        // Fim da rota: resumo do dia (o "Desfazer" da última parada continua no alto)
        AsyncData(value: final r?) when r.isDone => Stack(
          children: [
            Positioned.fill(child: SummaryView(route: r)),
            if (_undo != null)
              Positioned(
                left: 16,
                right: 16,
                top: MediaQuery.paddingOf(context).top + 12,
                child: _UndoBar(
                  text: _undo!.text,
                  action: l.runUndo,
                  onTap: _undoNow,
                ),
              ),
          ],
        ),
        AsyncData(value: final r?) => _Run(
          route: r,
          busy: _busy,
          undo: _undo?.text,
          onUndoLast: _undoNow,
          onComplete: _complete,
          onDelivered: _delivered,
          onNotDelivered: _notDelivered,
          onNavigate: _navigate,
          onReoptimize: _reoptimize,
          onFinish: () => _finish(r),
          onUndo: (s) => _actions.complete(_id, s.id, 'pending'),
        ),
        AsyncData() => _NotSaved(
          message: l.runNotSaved,
          onRetry: () => ref.read(runRepositoryProvider).download(_id),
        ),
        AsyncError() => _NotSaved(
          message: l.runNotSaved,
          onRetry: () => ref.invalidate(runRouteProvider(_id)),
        ),
        _ => Center(child: CircularProgressIndicator(color: c.accent)),
      },
    );
  }
}

class _Run extends ConsumerWidget {
  const _Run({
    required this.route,
    required this.busy,
    required this.undo,
    required this.onUndoLast,
    required this.onComplete,
    required this.onDelivered,
    required this.onNotDelivered,
    required this.onNavigate,
    required this.onReoptimize,
    required this.onFinish,
    required this.onUndo,
  });

  final void Function(Stop) onDelivered;

  final RouteDetail route;
  final bool busy;
  final String? undo;
  final VoidCallback onUndoLast;
  final Future<void> Function(Stop, String, {String? reason}) onComplete;
  final void Function(Stop) onNotDelivered;
  final void Function(Stop) onNavigate;
  final VoidCallback onReoptimize;
  final VoidCallback onFinish;
  final void Function(Stop) onUndo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final next = route.nextStop;
    final here = ref.watch(runPositionProvider).value;
    final away = next?.location != null && here != null
        ? distanceM(here, next!.location!)
        : null;
    final arrived = away != null && away <= arrivalRadiusM && route.isRunning;

    return LayoutBuilder(
      builder: (context, box) {
        final mapH = box.maxHeight * 0.40;
        final mapBuilder = ref.watch(routeMapBuilderProvider);
        return Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: mapH + 26,
              child: mapBuilder(
                route: route,
                bottomInset: 40,
                focus: next,
                run: true,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: SafeArea(
                bottom: false,
                child: _TopBar(
                  route: route,
                  onList: () => showRunStopsSheet(context, route, onUndo),
                ),
              ),
            ),
            if (undo != null)
              Positioned(
                left: 16,
                right: 16,
                top: MediaQuery.paddingOf(context).top + 70,
                child: _UndoBar(
                  text: undo!,
                  action: l.runUndo,
                  onTap: onUndoLast,
                ),
              ),
            if (arrived)
              Positioned(
                left: 16,
                right: 16,
                top: mapH - 66,
                child: _ArrivalBanner(
                  text: l.runArrived(away.round()),
                  action: l.runMarkDelivered,
                  onTap: () => onDelivered(next!),
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              top: mapH,
              bottom: 0,
              child: _Sheet(
                child: next == null
                    ? _Finished(route: route, onFinish: onFinish)
                    : _NextStop(
                        route: route,
                        stop: next,
                        busy: busy,
                        onComplete: onComplete,
                        onDelivered: onDelivered,
                        onNotDelivered: onNotDelivered,
                        onNavigate: onNavigate,
                        onReoptimize: onReoptimize,
                        onFinish: onFinish,
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.route, required this.onList});

  final RouteDetail route;
  final VoidCallback onList;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final ordered = route.ordered;
    final done = ordered.where((s) => !s.isPending).length;
    final last = ordered.lastOrNull?.eta;
    final pending = ref.watch(pendingSyncProvider).value ?? 0;

    BoxDecoration pill() => BoxDecoration(
      color: c.surface,
      borderRadius: BorderRadius.circular(22),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.12),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 0),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: l.runStops,
            child: InkWell(
              onTap: onList,
              customBorder: const CircleBorder(),
              child: Container(
                width: 44,
                height: 44,
                decoration: pill(),
                child: Icon(Icons.format_list_bulleted, color: c.ink),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: pill(),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Text(
                        l.runProgress(done, ordered.length),
                        style: Mono.s(c.ink),
                      ),
                      const Spacer(),
                      if (last != null)
                        Text(
                          l.runEndsAt(clockOf(last)),
                          style: Mono.s(c.muted),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: ordered.isEmpty ? 0 : done / ordered.length,
                      minHeight: 4,
                      color: c.ink,
                      backgroundColor: c.divider,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (pending > 0) ...[
            const SizedBox(width: 8),
            Tooltip(
              message: l.runPendingSync(pending),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: pill(),
                child: Row(
                  children: [
                    Icon(Icons.cloud_off_outlined, size: 17, color: c.ink2),
                    const SizedBox(width: 6),
                    Text('$pending', style: Mono.s(c.ink2)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ArrivalBanner extends StatelessWidget {
  const _ArrivalBanner({
    required this.text,
    required this.action,
    required this.onTap,
  });

  final String text, action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    return Container(
      height: 52,
      padding: const EdgeInsets.fromLTRB(16, 0, 6, 0),
      decoration: BoxDecoration(
        color: c.ink,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: Color(0xFF4ADE80),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: c.paper,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              backgroundColor: c.paper,
              foregroundColor: c.ink,
              minimumSize: const Size(0, 40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
            child: Text(
              action,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _UndoBar extends StatelessWidget {
  const _UndoBar({
    required this.text,
    required this.action,
    required this.onTap,
  });

  final String text, action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    return Material(
      color: c.surface,
      elevation: 6,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: c.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: onTap,
              style: TextButton.styleFrom(
                foregroundColor: c.accentText,
                minimumSize: const Size(0, 44),
              ),
              child: Text(
                action,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: SafeArea(top: false, child: child),
    );
  }
}

class _NextStop extends ConsumerWidget {
  const _NextStop({
    required this.route,
    required this.stop,
    required this.busy,
    required this.onComplete,
    required this.onDelivered,
    required this.onNotDelivered,
    required this.onNavigate,
    required this.onReoptimize,
    required this.onFinish,
  });

  final void Function(Stop) onDelivered;
  final RouteDetail route;
  final Stop stop;
  final bool busy;
  final Future<void> Function(Stop, String, {String? reason}) onComplete;
  final void Function(Stop) onNotDelivered;
  final void Function(Stop) onNavigate;
  final VoidCallback onReoptimize;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final units = ref.watch(unitsProvider);
    final leg = route.legs.where((g) => g.idx == route.currentLeg).firstOrNull;
    final app = ref.watch(navAppProvider).value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: NextStopCard(
              flat: true,
              sequence: stop.sequence ?? 0,
              caption: l.runNextStop,
              distanceLine: leg == null
                  ? ''
                  : '${formatDistance(leg.distanceM, units, locale)} · '
                        '${formatDuration(leg.durationS)}',
              eta: stop.eta == null ? '--:--' : clockOf(stop.eta!),
              etaCaption: l.runEtaCaption,
              address: stop.title,
              chips: [
                for (final comp in stop.complements) InfoChip(label: comp),
                if (stop.packageCount > 1)
                  InfoChip(
                    label: l.packagesCount(stop.packageCount),
                    variant: InfoChipVariant.accent,
                    icon: Icons.inventory_2_outlined,
                  ),
                if (stop.hasWindow)
                  InfoChip(
                    label:
                        '${_hhmm(stop.timeWindowStart)}–${_hhmm(stop.timeWindowEnd)}',
                    variant: InfoChipVariant.warn,
                    mono: true,
                  ),
              ],
              note: stop.notes,
            ),
          ),
        ),
        const SizedBox(height: 10),
        _NavigateButton(
          label: l.runNavigate,
          app: app == null ? null : l.runNavigateIn(app.label),
          onPressed: stop.location == null ? null : () => onNavigate(stop),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              flex: 135,
              child: SizedBox(
                height: 66,
                child: FilledButton.icon(
                  onPressed: () => onDelivered(stop),
                  icon: const Icon(Icons.check, size: 24),
                  label: Text(l.runDelivered),
                  style: FilledButton.styleFrom(
                    backgroundColor: c.accent,
                    foregroundColor: c.onAccent,
                    textStyle: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 100,
              child: SizedBox(
                height: 66,
                child: OutlinedButton(
                  onPressed: () => onNotDelivered(stop),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: c.ink,
                    side: BorderSide(color: c.ink, width: 2),
                    textStyle: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(l.runNotDelivered, textAlign: TextAlign.center),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (final (label, onTap) in [
              (l.runSkip, () => onComplete(stop, 'skipped')),
              (l.runReoptimize, busy ? null : onReoptimize),
              (l.runFinishDay, onFinish),
            ])
              Expanded(
                child: TextButton(
                  onPressed: onTap,
                  style: TextButton.styleFrom(
                    foregroundColor: c.ink2,
                    minimumSize: const Size.fromHeight(44),
                  ),
                  child: busy && label == l.runReoptimize
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: c.ink2,
                            semanticsLabel: l.runReoptimizing,
                          ),
                        )
                      : Text(
                          label,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
      ],
    );
  }
}

class _NavigateButton extends StatelessWidget {
  const _NavigateButton({required this.label, this.app, this.onPressed});

  final String label;
  final String? app;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    return SizedBox(
      height: 58,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: c.ink,
          foregroundColor: c.paper,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.navigation, size: 20),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            if (app != null) ...[
              const SizedBox(width: 8),
              Text(
                app!,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: c.paper.withValues(alpha: 0.7),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Em andamento, mas sem parada pendente na ordem (só sobraram as que não couberam).
class _Finished extends StatelessWidget {
  const _Finished({required this.route, required this.onFinish});

  final RouteDetail route;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    int count(String status) =>
        route.ordered.where((s) => s.status == status).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Text(l.runNoNext, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          l.runCompleteBody(
            count('delivered'),
            count('failed'),
            count('skipped'),
          ),
          style: TextStyle(fontSize: 15, color: c.muted),
        ),
        const Spacer(),
        PrimaryButton(label: l.runFinishDay, onPressed: onFinish),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _NotSaved extends StatelessWidget {
  const _NotSaved({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            SecondaryButton(label: l.commonRetry, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}

/// Lista das paradas durante a execução, com "Desfazer" nas já feitas.
Future<void> showRunStopsSheet(
  BuildContext context,
  RouteDetail route,
  void Function(Stop) onUndo,
) {
  final l = AppLocalizations.of(context);
  final c = Theme.of(context).extension<RotasColors>()!;
  final next = route.nextStop?.id;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.92,
      builder: (context, scroll) => ListView(
        controller: scroll,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              l.runStops,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          for (final s in route.ordered)
            ListTile(
              minTileHeight: 60,
              leading: StopBadge(
                number: s.sequence ?? 0,
                variant: switch (s.status) {
                  'delivered' || 'skipped' => StopBadgeVariant.delivered,
                  'failed' => StopBadgeVariant.failed,
                  _ when s.id == next => StopBadgeVariant.current,
                  _ => StopBadgeVariant.pending,
                },
              ),
              title: Text(
                s.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: s.isPending ? c.ink : c.muted,
                ),
              ),
              subtitle: Text(switch (s.status) {
                'delivered' => l.runDelivered,
                'failed' => l.runNotDelivered,
                'skipped' => l.runSkipped,
                _ => s.eta == null ? (s.district ?? '') : clockOf(s.eta!),
              }),
              trailing: s.isPending
                  ? null
                  : TextButton(
                      onPressed: () {
                        onUndo(s);
                        Navigator.pop(context);
                      },
                      child: Text(l.runUndo),
                    ),
            ),
          const SizedBox(height: 16),
        ],
      ),
    ),
  );
}

String _hhmm(String? t) => t == null ? '' : t.substring(0, 5);
