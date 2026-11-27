import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_error_text.dart';
import '../../../core/format/clock.dart';
import '../../../core/format/units.dart';
import '../../../core/map/route_map_view.dart';
import '../../../core/theme/rotas_theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/callout.dart';
import '../../../core/widgets/info_chip.dart';
import '../../../core/widgets/rotas_bottom_sheet.dart';
import '../../../core/widgets/stop_list_tile.dart';
import '../../../l10n/app_localizations.dart';
import '../../routes/data/route_repository.dart';
import '../../routes/domain/route_detail.dart';
import '../../routes/presentation/route_controller.dart';
import '../../run/presentation/run_controller.dart';
import '../../settings/presentation/me_controller.dart';

const _sheetInitial = 0.5;

/// Tela 7 do doc §6: rota otimizada (mockup RotaOtimizada.dc.html).
class OptimizedScreen extends ConsumerStatefulWidget {
  const OptimizedScreen({super.key, required this.routeId});

  final String routeId;

  @override
  ConsumerState<OptimizedScreen> createState() => _OptimizedScreenState();
}

class _OptimizedScreenState extends ConsumerState<OptimizedScreen> {
  Stop? _focus;
  bool _busy = false;

  Future<void> _reoptimize() async {
    setState(() => _busy = true);
    try {
      final jobId = await ref
          .read(routeRepositoryProvider)
          .optimize(widget.routeId);
      if (mounted) {
        context.pushReplacement(
          '/routes/${widget.routeId}/optimizing?job=$jobId',
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(apiErrorText(AppLocalizations.of(context), e)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final units = ref.watch(unitsProvider);
    final route = ref.watch(routeControllerProvider(widget.routeId)).value;
    if (route == null) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator(color: c.accent)),
      );
    }
    final mapBuilder = ref.watch(routeMapBuilderProvider);

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, box) => Stack(
          children: [
            Positioned.fill(
              child: mapBuilder(
                route: route,
                bottomInset: box.maxHeight * _sheetInitial,
                focus: _focus,
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 14, 12, 0),
                child: Row(
                  children: [
                    _Floating(
                      child: IconButton(
                        tooltip: l.commonBack,
                        icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                        onPressed: () => context.go('/'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _Floating(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                route.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (route.savedMeters >= 100)
                              InfoChip(
                                label: l.optimizedSaved(
                                  formatDistance(
                                    route.savedMeters,
                                    units,
                                    locale,
                                  ),
                                ),
                                variant: InfoChipVariant.ok,
                                compact: true,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            RotasBottomSheet.draggable(
              initialSize: _sheetInitial,
              minSize: 0.25,
              builder: (context, scroll) => Column(
                children: [
                  Expanded(
                    child: _Sheet(
                      route: route,
                      units: units,
                      scroll: scroll,
                      busy: _busy,
                      onTapStop: (s) => setState(() => _focus = s),
                      onReoptimize: _reoptimize,
                    ),
                  ),
                  _Footer(route: route),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.route,
    required this.units,
    required this.scroll,
    required this.busy,
    required this.onTapStop,
    required this.onReoptimize,
  });

  final RouteDetail route;
  final String units;
  final ScrollController scroll;
  final bool busy;
  final ValueChanged<Stop> onTapStop;
  final VoidCallback onReoptimize;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dep = route.departureAt;
    final duration = route.totalDurationS;
    final out = route.outOfRoute;
    final ordered = route.ordered;

    return ListView(
      controller: scroll,
      padding: EdgeInsets.zero,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            children: [
              _Total(
                value: route.totalDistanceM == null
                    ? '–'
                    : formatDistanceValue(route.totalDistanceM!, units, locale),
                unit: ' ${unitLabel(units)}',
                label: l.optimizedDistance,
              ),
              _Total(
                value: duration == null ? '–' : formatDuration(duration),
                label: l.optimizedDuration,
              ),
              _Total(
                value: dep == null || duration == null
                    ? '–'
                    : clockPlus(dep, duration),
                label: l.optimizedEnd,
              ),
            ],
          ),
        ),
        Divider(color: c.divider),
        if (!route.isOptimized)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Callout(
              icon: Icons.refresh,
              title: l.optimizedStale,
              message: l.optimizedStaleBody,
              actionLabel: l.optimizedReoptimize,
              onTap: busy ? null : onReoptimize,
            ),
          ),
        if (out.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Callout(
              icon: Icons.error_outline,
              title: l.optimizedOutTitle(out.length),
              message: l.optimizedOutBody,
              actionLabel: l.optimizedOutAction,
              onTap: () => context.push('/routes/${route.id}/out'),
            ),
          ),
        _EndpointRow(
          label: l.optimizedFrom,
          address: route.startAddress,
          time: dep == null ? null : clockOf(dep),
        ),
        for (final (i, s) in ordered.indexed)
          StopListTile(
            title: s.title,
            subtitle: [
              if (s.district != null) s.district!,
              if (_legDistance(route, s) != null)
                formatDistance(_legDistance(route, s)!, units, locale),
            ].join(' · '),
            chips: [
              if (s.packageCount > 1)
                InfoChip(
                  label: l.packagesCount(s.packageCount),
                  variant: InfoChipVariant.accent,
                  compact: true,
                ),
              if (s.hasWindow)
                InfoChip(
                  label:
                      '${s.timeWindowStart?.substring(0, 5) ?? ''}–${s.timeWindowEnd?.substring(0, 5) ?? ''}',
                  variant: InfoChipVariant.warn,
                  compact: true,
                  mono: true,
                ),
            ],
            variant: StopTileVariant.optimized,
            sequence: s.sequence,
            eta: s.eta == null ? null : clockOf(s.eta!),
            showDivider: i < ordered.length - 1 || route.endMode != 'none',
            onTap: () => onTapStop(s),
          ),
        if (route.endMode == 'return')
          _EndpointRow(
            label: l.optimizedBackToStart,
            address: route.startAddress,
          )
        else if (route.endMode == 'address')
          _EndpointRow(label: l.optimizedArrival, address: route.endAddress),
        const SizedBox(height: 12),
      ],
    );
  }

  int? _legDistance(RouteDetail r, Stop s) =>
      r.legs.where((leg) => leg.toStopId == s.id).firstOrNull?.distanceM;
}

class _EndpointRow extends StatelessWidget {
  const _EndpointRow({required this.label, this.address, this.time});
  final String label;
  final String? address, time;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.divider)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Center(
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.surface,
                  border: Border.all(color: c.ink, width: 4),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              address == null ? label : '$label · $address',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
          if (time != null)
            Text(time!, style: Mono.s(c.muted).copyWith(fontSize: 15)),
        ],
      ),
    );
  }
}

class _Footer extends ConsumerStatefulWidget {
  const _Footer({required this.route});
  final RouteDetail route;

  @override
  ConsumerState<_Footer> createState() => _FooterState();
}

class _FooterState extends ConsumerState<_Footer> {
  bool _starting = false;

  /// RF-40: guarda a rota no celular, marca como iniciada e abre a execução.
  Future<void> _start() async {
    setState(() => _starting = true);
    try {
      await ref.read(runActionsProvider).start(widget.route.id);
      if (mounted) context.pushReplacement('/routes/${widget.route.id}/run');
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final route = widget.route;
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            _SquareButton(
              tooltip: l.optimizedReorder,
              icon: Icons.swap_vert,
              onPressed: route.ordered.length > 1
                  ? () => context.push('/routes/${route.id}/reorder')
                  : null,
            ),
            const SizedBox(width: 8),
            _SquareButton(
              tooltip: l.optimizedEditStops,
              icon: Icons.edit_outlined,
              onPressed: () => context.push('/routes/${route.id}'),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: PrimaryButton(
                label: l.optimizedStart,
                icon: Icons.play_arrow,
                loading: _starting,
                onPressed: route.isOptimized ? _start : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SquareButton extends StatelessWidget {
  const _SquareButton({
    required this.tooltip,
    required this.icon,
    this.onPressed,
  });
  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    return SizedBox(
      width: 62,
      height: 62,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: const Size(62, 62),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          side: BorderSide(color: c.fieldBorder, width: 1.5),
        ),
        onPressed: onPressed,
        child: Tooltip(
          message: tooltip,
          child: Icon(icon, color: c.ink),
        ),
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.value, this.unit, required this.label});
  final String value;
  final String? unit;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: Mono.l(c.ink).copyWith(fontSize: 22),
                ),
                if (unit != null)
                  TextSpan(
                    text: unit,
                    style: TextStyle(fontSize: 13, color: c.muted),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 12.5, color: c.muted)),
        ],
      ),
    );
  }
}

class _Floating extends StatelessWidget {
  const _Floating({required this.child, this.padding = EdgeInsets.zero});
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    return Container(
      height: 44,
      constraints: const BoxConstraints(minWidth: 44),
      padding: padding,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: c.ink.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}
