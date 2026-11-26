import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/env.dart';
import '../../../core/api/api_error_text.dart';
import '../../../core/map/pin_picker_map.dart';
import '../../../core/theme/rotas_theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/rotas_bottom_sheet.dart';
import '../../../l10n/app_localizations.dart';
import '../../routes/domain/route_detail.dart';
import '../../routes/presentation/route_controller.dart';

/// Tela 5 do doc §6: revisão de pinos (mockup Revisao.dc.html).
///
/// Uma parada duvidosa por vez. O pino fica no centro; o motorista arrasta o mapa até a porta.
/// - "Está certo": confirma sem mover (não vira referência permanente, doc §12).
/// - Mapa arrastado: "Usar esta posição" grava o pino e ele vale para as próximas vezes (RF-22).
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key, required this.routeId});

  final String routeId;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  /// Paradas já resolvidas nesta revisão (o servidor pode demorar a refletir).
  final _done = <String>{};
  int? _total;
  LonLat? _center;
  bool _busy = false;

  RouteController get _controller =>
      ref.read(routeControllerProvider(widget.routeId).notifier);

  List<Stop> _pending(RouteDetail d) => [
    for (final s in d.stops)
      if ((s.needsReview || s.location == null) && !_done.contains(s.id)) s,
  ];

  bool _moved(Stop s) {
    final c = _center;
    if (c == null) return false;
    if (s.location == null) return true;
    return _meters(c, s.location!) > 8;
  }

  Future<void> _act(Stop stop, Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      _done.add(stop.id);
      _center = null;
      final left = _pending(
        ref.read(routeControllerProvider(widget.routeId)).value!,
      );
      if (left.isEmpty && mounted) {
        final l = AppLocalizations.of(context);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.reviewDone)));
        context.pop();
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

  Future<void> _confirm(Stop stop) {
    final moved = _moved(stop);
    final at = moved ? _center! : stop.location!;
    return _act(
      stop,
      () => _controller.updateStop(stop.id, {
        'location': {'lon': at.lon, 'lat': at.lat},
        'pin_moved': moved,
      }),
    );
  }

  Future<void> _editAddress(Stop stop) async {
    final l = AppLocalizations.of(context);
    final text = TextEditingController(text: stop.rawAddress);
    final address = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.reviewEditAddress),
        content: TextField(controller: text, autofocus: true),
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
    if (address == null || address.isEmpty || address == stop.rawAddress) {
      return;
    }
    setState(() => _busy = true);
    try {
      // Endereço novo é geocodificado de novo; se ainda ficar duvidoso, continua na revisão.
      await _controller.updateStop(stop.id, {'raw_address': address});
      _center = null;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(apiErrorText(l, e))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final route = ref.watch(routeControllerProvider(widget.routeId)).value;
    if (route == null) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator(color: c.accent)),
      );
    }
    final pending = _pending(route);
    _total ??= pending.length;
    if (pending.isEmpty) {
      return Scaffold(body: Center(child: Text(l.reviewDone)));
    }
    final stop = pending.first;
    final index = _total! - pending.length + 1;
    final mapBuilder = ref.watch(pinPickerBuilderProvider);
    final initial =
        stop.location ??
        route.start ??
        const LonLat(lon: Env.defaultLon, lat: Env.defaultLat);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: mapBuilder(
              key: ValueKey(stop.id),
              initial: initial,
              zoom: stop.location != null ? 17.5 : 14,
              onCenterChanged: (p) => setState(() => _center = p),
            ),
          ),
          // Pino fixo: a ponta fica exatamente no centro da tela, que é o centro do mapa.
          Positioned.fill(
            child: IgnorePointer(
              child: Stack(
                children: [
                  Center(
                    child: Transform.translate(
                      offset: const Offset(0, -24),
                      child: Icon(Icons.location_on, size: 52, color: c.accent),
                    ),
                  ),
                  Center(
                    child: Transform.translate(
                      offset: const Offset(0, -84),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: c.ink,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          l.reviewDragHint,
                          style: TextStyle(
                            color: c.paper,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 0),
              child: Row(
                children: [
                  _Floating(
                    child: IconButton(
                      tooltip: l.reviewClose,
                      icon: const Icon(Icons.close),
                      onPressed: () => context.pop(),
                    ),
                  ),
                  const Spacer(),
                  _Floating(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l.reviewTitle,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '$index/$_total',
                          style: Mono.s(c.ink).copyWith(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: RotasBottomSheet(
              child: _ReviewPanel(
                stop: stop,
                moved: _moved(stop),
                busy: _busy,
                onConfirm: () => _confirm(stop),
                onEdit: () => _editAddress(stop),
                onRemove: () =>
                    _act(stop, () => _controller.deleteStop(stop.id)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewPanel extends StatelessWidget {
  const _ReviewPanel({
    required this.stop,
    required this.moved,
    required this.busy,
    required this.onConfirm,
    required this.onEdit,
    required this.onRemove,
  });

  final Stop stop;
  final bool moved, busy;
  final VoidCallback onConfirm, onEdit, onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final text = Theme.of(context).textTheme;
    final notFound = stop.location == null;
    final meta = [
      if (stop.district != null) stop.district!,
      if (stop.packageCount > 1) l.packagesCount(stop.packageCount),
    ].join(' · ');

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: c.warnTint,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  notFound ? l.reviewTagNotFound : l.reviewTagApprox,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: c.onWarnTint,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(stop.title, style: text.headlineSmall?.copyWith(fontSize: 24)),
            if (meta.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(meta, style: text.bodySmall?.copyWith(fontSize: 14.5)),
            ],
            const SizedBox(height: 8),
            Text(
              _why(l, stop),
              style: text.bodyMedium?.copyWith(color: c.ink2),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: moved ? l.reviewUseHere : l.reviewConfirm,
              icon: Icons.check,
              loading: busy,
              // Sem coordenada, só dá para confirmar depois de arrastar o mapa.
              onPressed: notFound && !moved ? null : onConfirm,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: l.reviewEditAddress,
                    height: 50,
                    onPressed: busy ? null : onEdit,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SecondaryButton(
                    label: l.reviewRemove,
                    height: 50,
                    onPressed: busy ? null : onRemove,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Motivo da dúvida em linguagem simples, pela fonte e confiança (doc §12, tabela de confiança).
String _why(AppLocalizations l, Stop s) {
  if (s.location == null) return l.reviewWhyNotFound;
  final conf = s.geocodeConfidence ?? 0;
  if (s.geocodeSource == 'cnefe') {
    if (conf < 0.45) return l.reviewWhyStreet;
    if (conf < 0.55) return l.reviewWhyAmbiguous;
    if (conf < 0.7) return l.reviewWhyNeighbor;
  }
  return l.reviewWhyApprox;
}

double _meters(LonLat a, LonLat b) {
  const k = 111320.0;
  final dx =
      (a.lon - b.lon) * k * math.cos((a.lat + b.lat) / 2 * math.pi / 180);
  final dy = (a.lat - b.lat) * k;
  return math.sqrt(dx * dx + dy * dy);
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
