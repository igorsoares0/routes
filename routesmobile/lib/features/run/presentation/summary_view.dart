import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_error_text.dart';
import '../../../core/format/clock.dart';
import '../../../core/format/dates.dart';
import '../../../core/format/units.dart';
import '../../../core/theme/rotas_theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../l10n/app_localizations.dart';
import '../../routes/domain/route_detail.dart';
import '../../routes/presentation/routes_controller.dart';
import '../../settings/presentation/me_controller.dart';
import 'proof_screen.dart';

/// Tela 10 do doc §6: resumo do dia (mockup Resumo.dc.html, RF-46).
///
/// Tudo vem da rota guardada no celular: aparece mesmo sem sinal.
class SummaryView extends ConsumerStatefulWidget {
  const SummaryView({super.key, required this.route});

  final RouteDetail route;

  @override
  ConsumerState<SummaryView> createState() => _SummaryViewState();
}

class _SummaryViewState extends ConsumerState<SummaryView> {
  bool _duplicating = false;

  /// RF-10: mesma lista para o dia seguinte (precisa de sinal).
  Future<void> _duplicate() async {
    setState(() => _duplicating = true);
    try {
      final copy = await ref
          .read(routesControllerProvider.notifier)
          .duplicate(widget.route.id);
      if (!mounted) return;
      context.go('/');
      context.push('/routes/$copy');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(apiErrorText(AppLocalizations.of(context), e))),
      );
    } finally {
      if (mounted) setState(() => _duplicating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final units = ref.watch(unitsProvider);
    final r = widget.route;
    final stops = r.ordered;
    final delivered = stops.where((s) => s.status == 'delivered').length;
    final missed = stops.where((s) => s.status != 'delivered').toList();
    final day = r.startedAt ?? r.departureAt;
    final (d, m) = day == null
        ? ('', '')
        : dayAndMonth(DateTime.parse(day.substring(0, 19)), locale);
    final onRoad = r.startedAt != null && r.finishedAt != null
        ? DateTime.parse(r.finishedAt!)
              .difference(DateTime.parse(r.startedAt!))
              .inSeconds
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: c.ink,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(28),
                  ),
                ),
                padding: EdgeInsets.fromLTRB(
                  24,
                  MediaQuery.paddingOf(context).top + 26,
                  24,
                  26,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [
                        r.name.toUpperCase(),
                        if (d.isNotEmpty) '$d $m',
                      ].join(' · '),
                      style: Mono.overline(c.accent),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l.summaryClosed,
                      style: Theme.of(context).textTheme.displaySmall
                          ?.copyWith(color: c.paper),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('$delivered', style: Mono.xl(c.paper)),
                        const SizedBox(width: 10),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            l.summaryDeliveredOf(stops.length),
                            style: TextStyle(
                              fontSize: 16,
                              height: 1.3,
                              color: c.paper.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _StopsBar(stops: stops),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: _Stat(
                        label: l.summaryDistance,
                        value: r.totalDistanceM == null
                            ? '–'
                            : formatDistance(r.totalDistanceM!, units, locale),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Stat(
                        label: l.summaryTime,
                        value: onRoad == null ? '–' : formatDuration(onRoad),
                      ),
                    ),
                  ],
                ),
              ),
              if (r.savedMeters > 0)
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  decoration: BoxDecoration(
                    color: c.okTint,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '−${formatDistance(r.savedMeters, units, locale)}',
                        style: Mono.l(c.onOkTint).copyWith(fontSize: 30),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          l.summarySaved,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.35,
                            color: c.onOkTint,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (missed.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '${l.summaryNotDelivered}  '),
                        TextSpan(
                          text: '${missed.length}',
                          style: Mono.s(c.muted),
                        ),
                      ],
                    ),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: c.line),
                  ),
                  child: Column(
                    children: [
                      for (final (i, s) in missed.indexed)
                        _MissedRow(stop: s, last: i == missed.length - 1),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PrimaryButton(
                  label: l.runBackToRoutes,
                  onPressed: () => context.go('/'),
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: _duplicating ? null : _duplicate,
                  style: TextButton.styleFrom(
                    foregroundColor: c.ink,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: _duplicating
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: c.ink,
                          ),
                        )
                      : Text(
                          l.summaryDuplicate,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Uma barrinha por parada: laranja entregue, branca não entregue, apagada não feita.
class _StopsBar extends StatelessWidget {
  const _StopsBar({required this.stops});
  final List<Stop> stops;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    final gap = stops.length <= 60 ? 2.0 : 0.0;
    return Row(
      children: [
        for (final (i, s) in stops.indexed)
          Expanded(
            child: Container(
              height: 14,
              margin: EdgeInsets.only(left: i == 0 ? 0 : gap),
              decoration: BoxDecoration(
                color: switch (s.status) {
                  'delivered' => c.accent,
                  'pending' => c.paper.withValues(alpha: 0.2),
                  _ => c.paper,
                },
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label, value;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 12.5, color: c.muted)),
          const SizedBox(height: 4),
          Text(value, style: Mono.l(c.ink)),
        ],
      ),
    );
  }
}

class _MissedRow extends StatelessWidget {
  const _MissedRow({required this.stop, required this.last});
  final Stop stop;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final when = stop.completedAt == null ? null : clockOf(stop.completedAt!);
    final what = switch (stop.status) {
      'failed' => failureReasonLabel(l, stop.failureReason ?? 'other'),
      'skipped' => l.runSkipped,
      _ => l.summaryNotVisited,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: c.divider)),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: c.ink, width: 2),
            ),
            child: Text('${stop.sequence ?? ''}', style: Mono.s(c.ink)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stop.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  when == null ? what : '$what · $when',
                  style: TextStyle(fontSize: 13, color: c.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
