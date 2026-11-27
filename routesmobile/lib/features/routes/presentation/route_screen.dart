import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_error_text.dart';
import '../../../core/theme/rotas_theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/callout.dart';
import '../../../core/widgets/info_chip.dart';
import '../../../core/widgets/stop_list_tile.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/location/location_service.dart';
import '../../address/data/suggest_repository.dart';
import '../../address/presentation/address_field.dart';
import '../../paywall/presentation/plan_limit.dart';
import '../../settings/domain/me.dart';
import '../../settings/presentation/me_controller.dart';
import '../../stops/presentation/stop_edit_sheet.dart';
import '../domain/route_detail.dart';
import 'route_controller.dart';

/// Tela 3 do doc §6: nova rota / editar paradas (mockup NovaRota.dc.html).
class RouteScreen extends ConsumerStatefulWidget {
  const RouteScreen({super.key, required this.routeId});

  final String routeId;

  @override
  ConsumerState<RouteScreen> createState() => _RouteScreenState();
}

class _RouteScreenState extends ConsumerState<RouteScreen> {
  LonLat? _here; // posição do celular, para a cidade das sugestões
  final _locating = <String>[];

  RouteController get _controller =>
      ref.read(routeControllerProvider(widget.routeId).notifier);

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _add(List<String> addresses, {bool showSummary = false}) async {
    if (addresses.isEmpty) return;
    final l = AppLocalizations.of(context);
    setState(() => _locating.addAll(addresses));
    try {
      final summary = await _controller.addAddresses(addresses);
      if (!mounted || !showSummary) return;
      final text = [
        l.pasteResult(
          l.pasteLines(summary.entries),
          l.stopsCount(summary.stops),
        ),
        if (summary.grouped > 0) l.pasteResultGrouped(summary.grouped),
      ].join(' ');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    } catch (e) {
      _error(e);
    } finally {
      if (mounted) setState(() => _locating.removeWhere(addresses.contains));
    }
  }

  void _error(Object e) {
    if (mounted) showApiError(context, e); // limite do plano abre o paywall
  }

  @override
  void initState() {
    super.initState();
    ref.read(locationServiceProvider).lastKnown().then((p) {
      if (mounted && p != null) setState(() => _here = p);
    });
  }

  Future<void> _pick(AddressSuggestion s) async {
    setState(() => _locating.add(s.label));
    try {
      await _controller.addPicked(s);
    } catch (e) {
      _error(e);
    } finally {
      if (mounted) setState(() => _locating.remove(s.label));
    }
  }

  Future<void> _paste() async {
    final lines = await context.push<List<String>>(
      '/routes/${widget.routeId}/paste',
    );
    if (lines != null && lines.isNotEmpty) await _add(lines, showSummary: true);
  }

  Future<void> _rename(String current) async {
    final l = AppLocalizations.of(context);
    final text = TextEditingController(text: current);
    final name = await showDialog<String>(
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
            onPressed: () => Navigator.pop(context, text.text.trim()),
            child: Text(l.commonSave),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty || name == current) return;
    try {
      await _controller.rename(name);
    } catch (e) {
      _error(e);
    }
  }

  Future<void> _edit(Stop stop) async {
    final body = await showStopEditSheet(context, stop);
    if (body == null) return;
    try {
      switch (body) {
        case StopEditDelete():
          await _controller.deleteStop(stop.id);
        case StopEditUngroup():
          await _controller.ungroup(stop.id);
        case StopEditSave(:final changes):
          if (changes.isNotEmpty) {
            await _controller.updateStop(stop.id, changes);
          }
      }
    } catch (e) {
      _error(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final route = ref.watch(routeControllerProvider(widget.routeId));
    final detail = route.value;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
              child: Row(
                children: [
                  IconButton(
                    tooltip: l.commonBack,
                    icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                    onPressed: () => context.pop(),
                  ),
                  Expanded(
                    child: Text(
                      detail?.name ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  if (detail != null)
                    IconButton(
                      tooltip: l.routeRename,
                      icon: Icon(Icons.edit_outlined, color: c.ink2),
                      onPressed: () => _rename(detail.name),
                    ),
                ],
              ),
            ),
            Expanded(
              child: switch (route) {
                AsyncData(:final value) => _Body(
                  detail: value,
                  locating: _locating,
                  near: value.start ?? _here,
                  onSubmitAddress: (text) => _add([text]),
                  onPick: _pick,
                  onPaste: _paste,
                  onEdit: _edit,
                  onDelete: (s) =>
                      _controller.deleteStop(s.id).catchError(_error),
                  plan: ref.watch(planProvider),
                ),
                AsyncError(:final error) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          apiErrorText(l, error),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        SecondaryButton(
                          label: l.commonRetry,
                          onPressed: () => _controller.reload(),
                        ),
                      ],
                    ),
                  ),
                ),
                _ => Center(child: CircularProgressIndicator(color: c.accent)),
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: PrimaryButton(
                label: l.routeContinue(detail?.stops.length ?? 0),
                icon: Icons.arrow_forward,
                onPressed:
                    (detail?.stops.isNotEmpty ?? false) && _locating.isEmpty
                    ? () => context.push('/routes/${widget.routeId}/configure')
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.detail,
    required this.locating,
    required this.near,
    required this.onSubmitAddress,
    required this.onPick,
    required this.onPaste,
    required this.onEdit,
    required this.onDelete,
    this.plan,
  });

  /// Plano grátis: contador "12 de 15 paradas" (doc §6, tela 3).
  final Plan? plan;
  final RouteDetail detail;
  final List<String> locating;
  final LonLat? near;
  final ValueChanged<String> onSubmitAddress;
  final ValueChanged<AddressSuggestion> onPick;
  final VoidCallback onPaste;
  final void Function(Stop) onEdit;
  final void Function(Stop) onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final stops = detail.stops;
    final review = detail.reviewCount;

    return ListView(
      padding: const EdgeInsets.only(bottom: 12),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: AddressField(
            near: near,
            label: l.routeAddAddressLabel,
            hint: l.routeAddAddressHint,
            onPicked: onPick,
            onSubmitted: onSubmitAddress,
            inputDecoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: c.ink, width: 1.5),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: SecondaryButton(
            label: l.routePasteList,
            icon: Icons.content_paste,
            height: 50,
            onPressed: onPaste,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '${l.routeStopsHeader}  '),
                      TextSpan(
                        text: '${stops.length}',
                        style: TextStyle(
                          fontFamily: 'GeistMono',
                          color: c.muted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (plan != null && plan!.free)
                _StopsOfLimit(count: stops.length, limit: plan!.maxStops),
            ],
          ),
        ),
        if (review > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Callout(
              count: review,
              title: l.routeReviewTitle(review),
              message: l.routeReviewBody,
              actionLabel: l.routeReviewAction,
              onTap: () => context.push('/routes/${detail.id}/review'),
            ),
          ),
        if (stops.isEmpty && locating.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Text(
              l.routeEmptyStops,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: c.muted),
            ),
          )
        else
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
                for (final (i, s) in stops.indexed)
                  _tile(
                    context,
                    s,
                    last: i == stops.length - 1 && locating.isEmpty,
                  ),
                for (final (i, a) in locating.indexed)
                  StopListTile(
                    title: l.stopLocating(a),
                    variant: StopTileVariant.locating,
                    showDivider: i < locating.length - 1,
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _tile(BuildContext context, Stop s, {required bool last}) {
    final l = AppLocalizations.of(context);
    final subtitle = s.location == null
        ? l.stopNotFound
        : s.needsReview
        ? l.stopReviewHint
        : s.district;
    return StopListTile(
      title: s.title,
      subtitle: subtitle,
      variant: s.needsReview ? StopTileVariant.review : StopTileVariant.draft,
      chips: [
        if (s.packageCount > 1)
          InfoChip(
            label: l.packagesCount(s.packageCount),
            variant: InfoChipVariant.accent,
            compact: true,
          ),
        for (final comp in s.complements) InfoChip(label: comp, compact: true),
        if (s.hasWindow)
          InfoChip(
            label: '${_hhmm(s.timeWindowStart)}–${_hhmm(s.timeWindowEnd)}',
            variant: InfoChipVariant.warn,
            compact: true,
            mono: true,
          ),
      ],
      onTap: () => onEdit(s),
      onRemove: () => onDelete(s),
      removeTooltip: l.commonRemove,
      showDivider: !last,
    );
  }
}

/// "12 de 15 paradas": no limite fica âmbar; tocar abre o paywall.
class _StopsOfLimit extends StatelessWidget {
  const _StopsOfLimit({required this.count, required this.limit});

  final int count, limit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final full = count >= limit;
    return TextButton(
      onPressed: () => openPaywall(context),
      style: TextButton.styleFrom(
        foregroundColor: full ? c.onWarnTint : c.muted,
        backgroundColor: full ? c.warnTint : null,
        minimumSize: const Size(0, 36),
        padding: const EdgeInsets.symmetric(horizontal: 10),
      ),
      child: Text(
        l.routeStopsOfLimit(count, limit),
        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
      ),
    );
  }
}

String _hhmm(String? t) => t == null ? '' : t.substring(0, 5);
