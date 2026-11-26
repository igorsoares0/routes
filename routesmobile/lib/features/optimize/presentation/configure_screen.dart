import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_error.dart';
import '../../../core/api/api_error_text.dart';
import '../../../core/format/clock.dart';
import '../../../core/location/location_service.dart';
import '../../../core/theme/rotas_theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../l10n/app_localizations.dart';
import '../../address/data/suggest_repository.dart';
import '../../address/presentation/address_field.dart';
import '../../routes/data/route_repository.dart';
import '../../routes/domain/route_detail.dart';
import '../../routes/presentation/route_controller.dart';

/// Tela 6 do doc §6: configurar e otimizar (mockup Configurar.dc.html).
/// Partida (RF-16), chegada (sem / voltar / outro lugar) e horário de saída.
class ConfigureScreen extends ConsumerStatefulWidget {
  const ConfigureScreen({super.key, required this.routeId});

  final String routeId;

  @override
  ConsumerState<ConfigureScreen> createState() => _ConfigureScreenState();
}

class _ConfigureScreenState extends ConsumerState<ConfigureScreen> {
  bool _busy = false;
  bool _locating = false;
  bool _autoTried = false;

  RouteController get _controller =>
      ref.read(routeControllerProvider(widget.routeId).notifier);

  Future<void> _save(Map<String, dynamic> body) async {
    setState(() => _busy = true);
    try {
      await _controller.updateRoute(body);
    } on ApiError catch (e) {
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      final text = e.code == 'validation_error'
          ? l.configPlaceNotFound
          : apiErrorText(l, e);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Endereço com autocompletar (RF-11). Devolve a sugestão escolhida (já localizada) ou o
  /// texto digitado.
  Future<Object?> _askAddress(String title, String? current, LonLat? near) {
    final l = AppLocalizations.of(context);
    return showDialog<Object>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: AddressField(
              near: near,
              initialText: current,
              autofocus: true,
              onPicked: (s) => Navigator.pop(context, s),
              onSubmitted: (text) => Navigator.pop(context, text),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.commonCancel),
          ),
        ],
      ),
    );
  }

  /// Corpo do PATCH para um lugar: coordenada da sugestão ou endereço a geocodificar.
  Map<String, dynamic> _place(String field, Object answer) =>
      answer is AddressSuggestion
      ? {
          field: {'lon': answer.location!.lon, 'lat': answer.location!.lat},
          '${field}_address': answer.text,
        }
      : {'${field}_address': answer as String};

  Future<void> _pickStart(RouteDetail r) async {
    final l = AppLocalizations.of(context);
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.my_location),
              title: Text(l.configUseLocation),
              onTap: () => Navigator.pop(context, 'location'),
            ),
            ListTile(
              leading: const Icon(Icons.edit_location_alt_outlined),
              title: Text(l.configTypeAddress),
              onTap: () => Navigator.pop(context, 'address'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (choice == 'location') return _useLocation();
    if (choice != 'address' || !mounted) return;
    final answer = await _askAddress(
      l.configStartPrompt,
      r.startAddress,
      r.start,
    );
    if (answer != null && answer != '') await _save(_place('start', answer));
  }

  /// RF-16: partida pela localização atual. [auto] = tentativa silenciosa ao abrir a tela
  /// (só se a permissão já foi dada; nunca pede permissão sozinho).
  Future<void> _useLocation({bool auto = false}) async {
    final loc = ref.read(locationServiceProvider);
    var access = await loc.status();
    if (auto && access != LocationAccess.granted) return;
    if (access == LocationAccess.denied && mounted) {
      access =
          await context.push<LocationAccess>('/location-permission') ??
          LocationAccess.denied;
    }
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    void tell(String msg, {VoidCallback? open}) =>
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            action: open == null
                ? null
                : SnackBarAction(label: l.permOpenSettings, onPressed: open),
          ),
        );
    switch (access) {
      case LocationAccess.deniedForever:
        return tell(l.permDeniedForever, open: loc.openAppSettings);
      case LocationAccess.serviceOff:
        return tell(l.permServiceOff, open: loc.openLocationSettings);
      case LocationAccess.denied:
        return;
      case LocationAccess.granted:
        break;
    }
    setState(() => _locating = true);
    final here = await loc.current();
    if (!mounted) return;
    setState(() => _locating = false);
    if (here == null) {
      if (!auto) tell(l.permNoFix);
      return;
    }
    await _save({
      'start': {'lon': here.lon, 'lat': here.lat},
    });
  }

  Future<void> _setEnd(RouteDetail r, String mode) async {
    if (mode != 'address') return _save({'end_mode': mode});
    final l = AppLocalizations.of(context);
    final answer = await _askAddress(l.configEndPrompt, r.endAddress, r.start);
    if (answer != null && answer != '') {
      await _save({'end_mode': 'address', ..._place('end', answer)});
    }
  }

  Future<void> _pickDeparture(RouteDetail r) async {
    final now = DateTime.now();
    final current = r.departureAt;
    final picked = await showTimePicker(
      context: context,
      initialTime: current == null
          ? TimeOfDay.fromDateTime(now)
          : TimeOfDay(
              hour: int.parse(clockOf(current).substring(0, 2)),
              minute: int.parse(clockOf(current).substring(3, 5)),
            ),
    );
    if (picked == null) return;
    var at = DateTime(now.year, now.month, now.day, picked.hour, picked.minute);
    // Horário que já passou hoje = amanhã (rota preparada na véspera).
    if (at.isBefore(now.subtract(const Duration(minutes: 5)))) {
      at = at.add(const Duration(days: 1));
    }
    await _save({'departure_at': at.toUtc().toIso8601String()});
  }

  Future<void> _optimize(RouteDetail r) async {
    setState(() => _busy = true);
    try {
      final jobId = await ref.read(routeRepositoryProvider).optimize(r.id);
      if (mounted) {
        context.pushReplacement('/routes/${r.id}/optimizing?job=$jobId');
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
    final route = ref.watch(routeControllerProvider(widget.routeId)).value;
    // Doc §6: partida padrão = localização atual.
    if (route != null && route.start == null && !_autoTried) {
      _autoTried = true;
      Future.microtask(() => _useLocation(auto: true));
    }

    return Scaffold(
      body: SafeArea(
        child: route == null
            ? Center(child: CircularProgressIndicator(color: c.accent))
            : Column(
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
                          l.configTitle,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                      children: [
                        _PlacesCard(
                          route: route,
                          enabled: !_busy && !_locating,
                          startLabel: _locating
                              ? l.configLocating
                              : route.start == null
                              ? null
                              : route.startAddress ?? l.configMyLocation,
                          onPickStart: () => _pickStart(route),
                          onEnd: (mode) => _setEnd(route, mode),
                        ),
                        const SizedBox(height: 12),
                        _Card(
                          child: _Row(
                            title: l.configDeparture,
                            subtitle: l.configDepartureHint,
                            trailing: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(64, 44),
                                textStyle: Mono.s(c.ink).copyWith(fontSize: 15),
                              ),
                              onPressed: _busy
                                  ? null
                                  : () => _pickDeparture(route),
                              child: Text(
                                route.departureAt == null
                                    ? l.configNow
                                    : clockOf(route.departureAt!),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            _Stat(
                              value: route.stops.length,
                              label: l.configStops,
                            ),
                            _Stat(
                              value: route.packageCount,
                              label: l.configPackages,
                            ),
                            _Stat(
                              value: route.stops
                                  .where((s) => s.hasWindow)
                                  .length,
                              label: l.configWindows,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (route.start == null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(
                              l.configNeedStart,
                              style: TextStyle(fontSize: 13, color: c.muted),
                            ),
                          ),
                        PrimaryButton(
                          label: l.configOptimize,
                          icon: Icons.auto_awesome,
                          loading: _busy,
                          onPressed: route.start == null || route.stops.isEmpty
                              ? null
                              : () => _optimize(route),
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

class _PlacesCard extends StatelessWidget {
  const _PlacesCard({
    required this.route,
    required this.enabled,
    required this.startLabel,
    required this.onPickStart,
    required this.onEnd,
  });

  final RouteDetail route;
  final bool enabled;

  /// Texto da partida; null = ainda não escolhida.
  final String? startLabel;
  final VoidCallback onPickStart;
  final ValueChanged<String> onEnd;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final label = TextStyle(
      fontSize: 12.5,
      fontWeight: FontWeight.w600,
      color: c.muted,
    );
    final hasStart = startLabel != null;
    return _Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.configStart, style: label),
            InkWell(
              onTap: enabled ? onPickStart : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        startLabel ?? l.configStartNone,
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w600,
                          color: hasStart ? c.ink : c.accentText,
                        ),
                      ),
                    ),
                    Icon(Icons.chevron_right, color: c.muted),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(l.configEnd, style: label),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: 'none', label: Text(l.configEndNone)),
                  ButtonSegment(
                    value: 'return',
                    label: Text(l.configEndReturn),
                  ),
                  ButtonSegment(
                    value: 'address',
                    label: Text(l.configEndOther),
                  ),
                ],
                selected: {route.endMode},
                onSelectionChanged: enabled ? (s) => onEnd(s.first) : null,
              ),
            ),
            if (route.endMode == 'address' && route.endAddress != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: InkWell(
                  onTap: enabled ? () => onEnd('address') : null,
                  child: Text(
                    route.endAddress!,
                    style: TextStyle(fontSize: 14, color: c.ink2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.line),
      ),
      child: child,
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.title,
    required this.subtitle,
    required this.trailing,
  });
  final String title, subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 13.5, color: c.muted),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$value', style: Mono.l(c.ink)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 12.5, color: c.muted)),
          ],
        ),
      ),
    );
  }
}
