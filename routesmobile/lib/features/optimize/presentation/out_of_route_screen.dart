import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_error_text.dart';
import '../../../core/theme/rotas_theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../l10n/app_localizations.dart';
import '../../routes/data/route_repository.dart';
import '../../routes/domain/route_detail.dart';
import '../../routes/presentation/route_controller.dart';
import '../../stops/presentation/stop_edit_sheet.dart';

/// Tela 7b do doc §6: paradas fora da rota (mockup NaoEncaixadas.dc.html).
class OutOfRouteScreen extends ConsumerStatefulWidget {
  const OutOfRouteScreen({super.key, required this.routeId});

  final String routeId;

  @override
  ConsumerState<OutOfRouteScreen> createState() => _OutOfRouteScreenState();
}

class _OutOfRouteScreenState extends ConsumerState<OutOfRouteScreen> {
  bool _busy = false;

  RouteController get _controller =>
      ref.read(routeControllerProvider(widget.routeId).notifier);

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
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

  Future<void> _changeTime(Stop s) async {
    final result = await showStopEditSheet(context, s);
    if (result is StopEditSave && result.changes.isNotEmpty) {
      await _run(() => _controller.updateStop(s.id, result.changes));
    } else if (result is StopEditDelete) {
      await _run(() => _controller.deleteStop(s.id));
    }
  }

  Future<void> _reoptimize() => _run(() async {
    final jobId = await ref
        .read(routeRepositoryProvider)
        .optimize(widget.routeId);
    if (mounted) {
      context.pushReplacement(
        '/routes/${widget.routeId}/optimizing?job=$jobId',
      );
    }
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final route = ref.watch(routeControllerProvider(widget.routeId)).value;
    final out = route?.outOfRoute ?? [];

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
                  Text(
                    l.outTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  if (out.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                      child: Text(
                        l.outIntro(out.length),
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.4,
                          color: c.ink2,
                        ),
                      ),
                    ),
                  for (final s in out)
                    _OutCard(
                      stop: s,
                      reason: route!.unassignedReason(s.id),
                      busy: _busy,
                      onChangeTime: () => _changeTime(s),
                      onRemoveWindow: () => _run(
                        () => _controller.updateStop(s.id, {
                          'time_window_start': null,
                          'time_window_end': null,
                        }),
                      ),
                      onRemove: () => _run(() => _controller.deleteStop(s.id)),
                      onPlacePin: () =>
                          context.push('/routes/${widget.routeId}/review'),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      label: l.outContinue,
                      height: 62,
                      onPressed: () => context.pop(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: PrimaryButton(
                      label: l.optimizedReoptimize,
                      loading: _busy,
                      onPressed: _reoptimize,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OutCard extends StatelessWidget {
  const _OutCard({
    required this.stop,
    required this.reason,
    required this.busy,
    required this.onChangeTime,
    required this.onRemoveWindow,
    required this.onRemove,
    required this.onPlacePin,
  });

  final Stop stop;
  final String? reason;
  final bool busy;
  final VoidCallback onChangeTime, onRemoveWindow, onRemove, onPlacePin;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final noPin = stop.location == null;
    final window =
        '${stop.timeWindowStart?.substring(0, 5) ?? ''}–${stop.timeWindowEnd?.substring(0, 5) ?? ''}';
    final why = noPin
        ? l.outNoPin
        : reason == 'time_window'
        ? l.outWindow(window)
        : l.outUnreachable;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                noPin ? Icons.location_off_outlined : Icons.schedule,
                color: c.onWarnTint,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stop.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      why,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.4,
                        color: c.ink2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (noPin)
            SecondaryButton(
              label: l.outPlacePin,
              icon: Icons.place_outlined,
              onPressed: busy ? null : onPlacePin,
            )
          else if (reason == 'time_window')
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: l.outChangeTime,
                    onPressed: busy ? null : onChangeTime,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SecondaryButton(
                    label: l.outRemoveWindow,
                    onPressed: busy ? null : onRemoveWindow,
                  ),
                ),
              ],
            ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: c.danger),
            onPressed: busy ? null : onRemove,
            child: Text(l.outRemove),
          ),
        ],
      ),
    );
  }
}
