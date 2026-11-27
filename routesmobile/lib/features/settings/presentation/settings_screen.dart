import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/api/api_error_text.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/locale.dart';
import '../../../core/theme/rotas_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/format/dates.dart';
import '../../auth/presentation/login_screen.dart' show pickLanguage;
import '../../paywall/data/purchases.dart';
import '../../paywall/presentation/plan_limit.dart';
import '../data/me_repository.dart';
import '../domain/me.dart';
import 'me_controller.dart';

/// Tela 12 do doc §6: configurações (mockup Ajustes.dc.html). RF-02 a RF-05.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _busy = false;

  MeController get _me => ref.read(meControllerProvider.notifier);

  void _error(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(apiErrorText(AppLocalizations.of(context), e))),
    );
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      _error(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<T?> _choose<T>(List<(T, String)> options) => showModalBottomSheet<T>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (value, label) in options)
            ListTile(
              title: Text(label),
              onTap: () => Navigator.pop(context, value),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );

  Future<void> _pickNav(AppLocalizations l) async {
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    final v = await _choose<String>([
      ('auto', l.navAuto),
      ('waze', l.navWaze),
      ('google_maps', l.navGoogle),
      if (ios) ('apple_maps', l.navApple),
    ]);
    if (v != null) await _run(() => _me.setPrefs({'nav_app': v}));
  }

  Future<void> _pickServiceTime(AppLocalizations l) async {
    final v = await _choose<int>([
      for (final m in const [1, 2, 3, 5, 8, 10]) (m * 60, l.minutesShort(m)),
    ]);
    if (v != null) await _run(() => _me.setPrefs({'service_time_s': v}));
  }

  Future<void> _pickUnits(AppLocalizations l) async {
    final v = await _choose<String>([('km', l.unitsKm), ('mi', l.unitsMi)]);
    if (v != null) await _run(() => _me.setPrefs({'units': v}));
  }

  Future<void> _pickLanguage() async {
    await pickLanguage(context, ref);
    // A conta guarda o idioma também (RF-05), para mensagens futuras do servidor.
    await _run(
      () => _me.patch({'locale': apiLocale(ref.read(localeProvider))}),
    );
  }

  Future<void> _export(AppLocalizations l) => _run(() async {
    final data = await ref.read(meRepositoryProvider).export();
    final bytes = utf8.encode(const JsonEncoder.withIndent('  ').convert(data));
    await SharePlus.instance.share(
      ShareParams(
        subject: l.exportSubject,
        files: [XFile.fromData(bytes, mimeType: 'application/json')],
        fileNameOverrides: ['rotas-meus-dados.json'],
      ),
    );
  });

  /// RF-52: restaurar compras (outro celular, reinstalou o app).
  Future<void> _restore(AppLocalizations l) => _run(() async {
    final plan = await ref.read(purchasesProvider).restore();
    ref.invalidate(meControllerProvider);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(plan.pro ? l.paywallWelcome : l.paywallNothingToRestore),
      ),
    );
  });

  String _day(String? iso) => iso == null
      ? ''
      : formatShortDate(
          DateTime.parse(iso).toLocal(),
          Localizations.localeOf(context).toLanguageTag(),
        );

  Future<void> _delete(AppLocalizations l) async {
    final c = Theme.of(context).extension<RotasColors>()!;
    final pro = ref.read(planProvider)?.pro ?? false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.deleteTitle),
        // Assinatura ativa continua na loja (doc §21, RF-03): avisar
        content: Text(
          pro ? '${l.deleteBody}\n\n${l.deleteBodyPro}' : l.deleteBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.commonCancel),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: c.danger),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.deleteConfirm),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    await _run(() async {
      await ref.read(meRepositoryProvider).delete();
      await ref
          .read(authServiceProvider)
          .signOut(); // o roteador leva para o login
      messenger.showSnackBar(SnackBar(content: Text(l.deleteDone)));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final user = ref.watch(authStateProvider).value;
    final me = ref.watch(meControllerProvider).value;
    final prefs = me?.prefs ?? const Prefs();
    final plan = me?.plan;
    final language = switch (ref.watch(localeProvider)?.languageCode) {
      'pt' => 'Português',
      'en' => 'English',
      'es' => 'Español',
      _ => l.languageSystem,
    };
    final nav = switch (prefs.navApp) {
      'waze' => l.navWaze,
      'google_maps' => l.navGoogle,
      'apple_maps' => l.navApple,
      _ => l.navAuto,
    };

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: l.commonBack,
                  icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                  onPressed: () => context.pop(),
                ),
                Text(
                  l.settingsTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Spacer(),
                if (_busy)
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: c.accent,
                    ),
                  ),
                const SizedBox(width: 12),
              ],
            ),
            const SizedBox(height: 8),
            _Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                leading: CircleAvatar(
                  radius: 22,
                  backgroundColor: c.ink,
                  child: Text(
                    user?.initials ?? '',
                    style: TextStyle(
                      color: c.paper,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                title: Text(
                  me?.displayName ?? user?.displayName ?? user?.email ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: (me?.displayName ?? user?.displayName) != null
                    ? Text(me?.email ?? user?.email ?? '')
                    : null,
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: plan?.pro ?? false ? c.accent : c.divider,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    plan?.pro ?? false ? l.settingsPlanPro : l.settingsPlanFree,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: plan?.pro ?? false ? c.onAccent : c.ink2,
                    ),
                  ),
                ),
              ),
            ),
            _Section(l.settingsOnStreet),
            _Card(
              child: Column(
                children: [
                  _Row(
                    title: l.settingsNavApp,
                    value: nav,
                    onTap: () => _pickNav(l),
                  ),
                  _Row(
                    title: l.settingsServiceTime,
                    subtitle: l.serviceTimeHint,
                    value: l.minutesShort((prefs.serviceTimeS / 60).round()),
                    onTap: () => _pickServiceTime(l),
                  ),
                  _Row(
                    title: l.settingsProofOnDelivery,
                    subtitle: l.settingsProofOnDeliveryHint,
                    onTap: () => _run(
                      () => _me.setPrefs({
                        'proof_on_delivery': !prefs.proofOnDelivery,
                      }),
                    ),
                    trailing: Switch(
                      value: prefs.proofOnDelivery,
                      onChanged: _busy
                          ? null
                          : (v) => _run(
                              () => _me.setPrefs({'proof_on_delivery': v}),
                            ),
                    ),
                  ),
                  _Row(
                    title: l.settingsDistance,
                    value: prefs.units == 'mi' ? l.unitsMi : l.unitsKm,
                    onTap: () => _pickUnits(l),
                  ),
                  _Row(
                    title: l.settingsLanguage,
                    value: language,
                    onTap: _pickLanguage,
                    last: true,
                  ),
                ],
              ),
            ),
            _Section(l.settingsSubscription),
            _Card(
              child: Column(
                children: [
                  if (plan != null && plan.pro)
                    _Row(
                      title: plan.proStatus == 'in_trial'
                          ? l.settingsPlanTrialUntil(_day(plan.proUntil))
                          : l.settingsPlanProUntil(_day(plan.proUntil)),
                    )
                  else
                    _Row(
                      title: l.settingsPlanFreeRow,
                      value: l.settingsSeePro,
                      onTap: () => openPaywall(context),
                    ),
                  _Row(
                    title: l.settingsRestore,
                    onTap: _busy ? null : () => _restore(l),
                    last: true,
                  ),
                ],
              ),
            ),
            _Section(l.settingsYourData),
            _Card(
              child: Column(
                children: [
                  _Row(
                    title: l.settingsExport,
                    value: l.settingsExportFormat,
                    onTap: _busy ? null : () => _export(l),
                  ),
                  _Row(
                    title: l.settingsDelete,
                    danger: true,
                    onTap: _busy ? null : () => _delete(l),
                    last: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TextButton.icon(
              onPressed: _busy
                  ? null
                  : () => ref.read(authServiceProvider).signOut(),
              icon: const Icon(Icons.logout),
              label: Text(l.signOut),
            ),
            FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (context, snap) => Center(
                child: Text(
                  snap.hasData ? l.settingsVersion(snap.data!.version) : '',
                  style: TextStyle(fontSize: 12, color: c.muted),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 22, 8, 8),
      child: Text(title, style: Mono.overline(c.muted)),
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
      clipBehavior: Clip.antiAlias,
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
    this.subtitle,
    this.value,
    this.onTap,
    this.danger = false,
    this.last = false,
    this.trailing,
  });

  final String title;
  final String? subtitle, value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger, last;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: last ? null : Border(bottom: BorderSide(color: c.divider)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: danger ? c.danger : c.ink,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: TextStyle(fontSize: 13, color: c.muted),
                    ),
                ],
              ),
            ),
            if (value != null)
              Text(value!, style: TextStyle(fontSize: 14.5, color: c.ink2)),
            if (trailing != null)
              trailing!
            else if (onTap != null && !danger) ...[
              const SizedBox(width: 4),
              Icon(Icons.chevron_right, color: c.muted),
            ],
          ],
        ),
      ),
    );
  }
}
