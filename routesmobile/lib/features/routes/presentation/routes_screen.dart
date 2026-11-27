import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_error.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/format/dates.dart';
import '../../../core/format/units.dart';
import '../../../core/theme/rotas_theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../l10n/app_localizations.dart';
import '../../paywall/presentation/plan_limit.dart';
import '../../run/presentation/run_controller.dart';
import '../../settings/presentation/me_controller.dart';
import '../domain/route_summary.dart';
import 'routes_controller.dart';

/// Tela 2 do doc §6: "Minhas rotas" (mockups Rotas.dc.html e RotasVazia.dc.html).
class RoutesScreen extends ConsumerStatefulWidget {
  const RoutesScreen({super.key});

  @override
  ConsumerState<RoutesScreen> createState() => _RoutesScreenState();
}

class _RoutesScreenState extends ConsumerState<RoutesScreen> {
  bool _creating = false;

  Future<void> _create() async {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    setState(() => _creating = true);
    try {
      final name = l.routeDefaultName(formatShortDate(DateTime.now(), locale));
      final id = await ref.read(routesControllerProvider.notifier).create(name);
      if (mounted) context.push('/routes/$id');
    } on ApiError catch (e) {
      if (mounted) _showError(e);
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  void _showError(Object e) {
    if (isPlanLimit(e)) {
      openPaywall(context); // ex.: duplicar rota maior que o plano grátis
      return;
    }
    final l = AppLocalizations.of(context);
    final msg = e is ApiError && e.isNetwork ? l.errorNetwork : l.errorGeneric;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final routes = ref.watch(routesControllerProvider);
    final isEmpty = routes.hasValue && routes.value!.isEmpty;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(date: formatHeaderDate(DateTime.now(), locale)),
            const _RunningBanner(),
            Expanded(
              child: switch (routes) {
                AsyncData(:final value) when value.isEmpty =>
                  const _EmptyState(),
                AsyncData(:final value) => RefreshIndicator(
                  color: c.accent,
                  onRefresh: () =>
                      ref.read(routesControllerProvider.notifier).refresh(),
                  child: _RouteList(routes: value, onError: _showError),
                ),
                AsyncError(:final error) => _ErrorState(
                  error: error,
                  onRetry: () =>
                      ref.read(routesControllerProvider.notifier).refresh(),
                ),
                _ => Center(child: CircularProgressIndicator(color: c.accent)),
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: PrimaryButton(
                label: isEmpty ? l.routesCreateFirst : l.routesNew,
                icon: Icons.add,
                loading: _creating,
                onPressed: routes.hasValue ? _create : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Rota em andamento guardada no celular: abre mesmo sem sinal (doc §18, offline).
class _RunningBanner extends ConsumerWidget {
  const _RunningBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final running = ref.watch(localRunningProvider).value ?? const [];
    if (running.isEmpty) return const SizedBox.shrink();
    final r = running.first;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Material(
        color: c.ink,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.push('/routes/${r.id}/run'),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
            child: Row(
              children: [
                Icon(Icons.local_shipping_outlined, color: c.paper),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l.homeRunning(r.name),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: c.paper,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  l.homeContinue,
                  style: TextStyle(
                    color: c.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Icon(Icons.chevron_right, color: c.accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.date});
  final String date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final user = ref.watch(authStateProvider).value;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 12, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date.toUpperCase(), style: Mono.overline(c.muted)),
                const SizedBox(height: 4),
                Text(
                  l.routesTitle,
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ],
            ),
          ),
          if (kDebugMode) ...[
            IconButton(
              tooltip: l.devComponentsTitle,
              icon: const Icon(Icons.widgets_outlined),
              onPressed: () => context.push('/dev/components'),
            ),
          ],
          if (user != null)
            Semantics(
              button: true,
              label: l.accountMenu,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => context.push('/settings'),
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: c.ink,
                  child: Text(
                    user.initials,
                    style: TextStyle(
                      color: c.paper,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RouteList extends StatelessWidget {
  const _RouteList({required this.routes, required this.onError});

  final List<RouteSummary> routes;
  final void Function(Object) onError;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 8),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
          child: Text(
            l.routesSectionAll,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: c.line),
          ),
          child: Column(
            children: [
              for (final (i, r) in routes.indexed)
                _RouteTile(
                  route: r,
                  last: i == routes.length - 1,
                  onError: onError,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RouteTile extends ConsumerWidget {
  const _RouteTile({
    required this.route,
    required this.last,
    required this.onError,
  });

  final RouteSummary route;
  final bool last;
  final void Function(Object) onError;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final (day, month) = dayAndMonth(route.displayDate, locale);
    final detail = route.totalDistanceM != null
        ? formatDistance(
            route.totalDistanceM!,
            ref.watch(unitsProvider),
            locale,
          )
        : l.routeNotOptimized;

    return InkWell(
      onTap: () => context.push(switch (route.routeStatus) {
        RouteStatus.optimized => '/routes/${route.id}/optimized',
        RouteStatus.inProgress || RouteStatus.done => '/routes/${route.id}/run',
        _ => '/routes/${route.id}',
      }),
      onLongPress: () => _showActions(context, ref),
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
        decoration: BoxDecoration(
          border: last ? null : Border(bottom: BorderSide(color: c.divider)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 44,
              child: Column(
                children: [
                  Text(day, style: Mono.l(c.ink).copyWith(fontSize: 19)),
                  const SizedBox(height: 2),
                  Text(
                    month,
                    style: TextStyle(
                      fontFamily: 'GeistMono',
                      fontSize: 10.5,
                      color: c.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    route.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${l.stopsCount(route.stopCount)} · $detail',
                    style: TextStyle(fontSize: 13.5, color: c.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _StatusPill(status: route.routeStatus),
            IconButton(
              tooltip: l.commonMoreActions,
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              icon: Icon(Icons.more_vert, color: c.muted),
              onPressed: () => _showActions(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showActions(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final controller = ref.read(routesControllerProvider.notifier);
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(l.routeActionRename),
              onTap: () => Navigator.pop(context, 'rename'),
            ),
            ListTile(
              leading: const Icon(Icons.copy_outlined),
              title: Text(l.routeActionDuplicate),
              onTap: () => Navigator.pop(context, 'duplicate'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(l.routeActionDelete),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (action == null || !context.mounted) return;
    try {
      switch (action) {
        case 'rename':
          final name = await _askName(context, route.name);
          if (name != null) await controller.rename(route.id, name);
        case 'duplicate':
          await controller.duplicate(route.id);
        case 'delete':
          if (await _confirmDelete(context)) await controller.delete(route.id);
      }
    } catch (e) {
      onError(e);
    }
  }

  Future<String?> _askName(BuildContext context, String current) {
    final l = AppLocalizations.of(context);
    final text = TextEditingController(text: current);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.routeRenameTitle),
        content: TextField(controller: text, autofocus: true, maxLength: 120),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.commonCancel),
          ),
          TextButton(
            onPressed: () {
              final name = text.text.trim();
              Navigator.pop(context, name.isEmpty ? null : name);
            },
            child: Text(l.commonSave),
          ),
        ],
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.routeDeleteConfirmTitle(route.name)),
        content: Text(l.routeDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.commonCancel),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: c.danger),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.routeActionDelete),
          ),
        ],
      ),
    );
    return ok ?? false;
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});
  final RouteStatus status;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final (String label, Color bg, Color fg) = switch (status) {
      RouteStatus.draft => (l.routeStatusDraft, c.divider, c.ink2),
      RouteStatus.optimizing => (
        l.routeStatusOptimizing,
        c.warnTint,
        c.onWarnTint,
      ),
      RouteStatus.optimized => (
        l.routeStatusOptimized,
        c.accentTint,
        c.onAccentTint,
      ),
      RouteStatus.inProgress => (l.routeStatusInProgress, c.accent, c.onAccent),
      RouteStatus.done => (l.routeStatusDone, c.okTint, c.onOkTint),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final text = Theme.of(context).textTheme;
    final steps = [
      (l.routesEmptyStep1Title, l.routesEmptyStep1Body),
      (l.routesEmptyStep2Title, l.routesEmptyStep2Body),
      (l.routesEmptyStep3Title, l.routesEmptyStep3Body),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: SizedBox(
            height: 200,
            child: CustomPaint(painter: _EmptyMapPainter(c)),
          ),
        ),
        const SizedBox(height: 22),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(l.routesEmptyTitle, style: text.headlineSmall),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            l.routesEmptyBody,
            style: text.bodyMedium?.copyWith(color: c.ink2),
          ),
        ),
        const SizedBox(height: 18),
        for (final (i, (title, body)) in steps.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: text.titleMedium),
                      Text(body, style: text.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Ilustração do estado vazio: ruas, trajeto tracejado, partida e destino (do mockup).
class _EmptyMapPainter extends CustomPainter {
  _EmptyMapPainter(this.c);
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
      ..strokeWidth = 5;
    for (final y in [0.23, 0.6, 0.86]) {
      canvas.drawLine(
        Offset(0, s.height * y),
        Offset(s.width, s.height * y),
        street,
      );
    }
    for (final x in [0.17, 0.42, 0.7]) {
      canvas.drawLine(
        Offset(s.width * x, 0),
        Offset(s.width * x, s.height),
        street,
      );
    }
    canvas.drawLine(
      Offset(-10, s.height * 0.95),
      Offset(s.width + 10, s.height * 0.18),
      Paint()
        ..color = dark ? const Color(0xFF302C26) : Colors.white
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round,
    );
    final path = Path()
      ..moveTo(s.width * 0.2, s.height * 0.77)
      ..cubicTo(
        s.width * 0.31,
        s.height * 0.68,
        s.width * 0.34,
        s.height * 0.5,
        s.width * 0.45,
        s.height * 0.45,
      )
      ..cubicTo(
        s.width * 0.6,
        s.height * 0.4,
        s.width * 0.67,
        s.height * 0.55,
        s.width * 0.78,
        s.height * 0.32,
      ); // fmt: skip
    final dash = Paint()
      ..color = c.ink
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 11) {
        canvas.drawPath(metric.extractPath(d, d + 2), dash);
      }
    }
    final start = Offset(s.width * 0.2, s.height * 0.77);
    canvas.drawCircle(start, 10, Paint()..color = c.paper);
    canvas.drawCircle(
      start,
      10,
      Paint()
        ..color = c.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    final dest = Rect.fromCenter(
      center: Offset(s.width * 0.78, s.height * 0.32),
      width: 44,
      height: 44,
    );
    final rr = RRect.fromRectAndRadius(dest, const Radius.circular(13));
    canvas.drawRRect(rr, Paint()..color = c.accent);
    canvas.drawRRect(
      rr,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    final plus = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      dest.center.translate(0, -10),
      dest.center.translate(0, 10),
      plus,
    );
    canvas.drawLine(
      dest.center.translate(-10, 0),
      dest.center.translate(10, 0),
      plus,
    );
  }

  @override
  bool shouldRepaint(_EmptyMapPainter old) => old.c != c;
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final network = error is ApiError && (error as ApiError).isNetwork;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              network ? Icons.cloud_off_outlined : Icons.error_outline,
              size: 40,
              color: c.muted,
            ),
            const SizedBox(height: 12),
            Text(
              network ? l.errorNetwork : l.errorGeneric,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            SecondaryButton(label: l.commonRetry, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
