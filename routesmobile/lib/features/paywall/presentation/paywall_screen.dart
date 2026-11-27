import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/env.dart';
import '../../../core/theme/rotas_theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/presentation/me_controller.dart';
import '../data/purchases.dart';

/// Tela 11 do doc §6: paywall (mockup Paywall.dc.html, RF-51 e RF-52).
///
/// Abre quando a API recusa por limite do plano grátis, pelo contador "12 de 15 paradas" ou
/// pelos Ajustes. Devolve true se a pessoa virou Pro.
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key, this.reason});

  /// stops | optimizations | null (aberto pelos Ajustes)
  final String? reason;

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  late final Future<Offer?> _offer = ref.read(purchasesProvider).offer();
  bool _buying = false, _restoring = false;

  void _snack(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _done(bool pro, String failText) async {
    final l = AppLocalizations.of(context);
    ref.invalidate(meControllerProvider); // limites novos em todas as telas
    if (!mounted) return;
    if (pro) {
      _snack(l.paywallWelcome);
      context.pop(true);
    } else {
      _snack(failText);
    }
  }

  Future<void> _buy() async {
    final l = AppLocalizations.of(context);
    setState(() => _buying = true);
    try {
      final plan = await ref.read(purchasesProvider).buy();
      await _done(plan.pro, l.paywallStoreError);
    } on PurchaseCancelled {
      // fechou a tela da loja: fica no paywall, sem mensagem
    } catch (_) {
      if (mounted) _snack(l.paywallStoreError);
    } finally {
      if (mounted) setState(() => _buying = false);
    }
  }

  Future<void> _restore() async {
    final l = AppLocalizations.of(context);
    setState(() => _restoring = true);
    try {
      final plan = await ref.read(purchasesProvider).restore();
      await _done(plan.pro, l.paywallNothingToRestore);
    } catch (_) {
      if (mounted) _snack(l.paywallStoreError);
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Theme.of(context).extension<RotasColors>()!;
    final plan = ref.watch(planProvider);
    final free = plan != null && plan.free ? plan.maxStops : 15;
    const proStops = 250;

    return Scaffold(
      backgroundColor: c.paper,
      body: SafeArea(
        child: FutureBuilder<Offer?>(
          future: _offer,
          builder: (context, snap) {
            final offer = snap.data;
            // Loja não respondeu ou produto não configurado
            final noOffer =
                snap.connectionState == ConnectionState.done && offer == null;
            final days = offer?.trialDays ?? 7;
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      tooltip: l.commonClose,
                      icon: const Icon(Icons.close),
                      onPressed: () => context.pop(false),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      children: [
                        if (widget.reason != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: c.warnTint,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              widget.reason == 'optimizations'
                                  ? l.paywallReasonOptimizations
                                  : l.paywallReasonStops(free),
                              style: TextStyle(
                                color: c.onWarnTint,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '$free',
                                style: Mono.l(c.muted).copyWith(
                                  fontSize: 54,
                                  fontWeight: FontWeight.w500,
                                  decoration: TextDecoration.lineThrough,
                                  decorationThickness: 3,
                                  decorationColor: c.muted,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text('$proStops', style: Mono.xl(c.accent)),
                            ],
                          ),
                        ),
                        Text(
                          l.paywallStopsLabel,
                          style: TextStyle(fontSize: 15, color: c.muted),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          l.paywallTitle,
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                        const SizedBox(height: 22),
                        _Benefit(
                          title: l.paywallBenefitStops(proStops),
                          hint: l.paywallBenefitStopsHint,
                        ),
                        _Benefit(
                          title: l.paywallBenefitOptimize,
                          hint: l.paywallBenefitOptimizeHint,
                        ),
                        _Benefit(
                          title: l.paywallBenefitTrial(days),
                          hint: l.paywallBenefitTrialHint,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: c.line),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.paywallPlanName,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l.paywallCancelAnytime,
                                style: TextStyle(fontSize: 13, color: c.muted),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              offer?.price ?? '…',
                              style: Mono.l(c.ink).copyWith(fontSize: 22),
                            ),
                            Text(
                              l.paywallPerMonth,
                              style: TextStyle(fontSize: 12.5, color: c.muted),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    label: l.paywallStartTrial(days),
                    loading: _buying,
                    onPressed: offer == null || _restoring ? null : _buy,
                  ),
                  if (noOffer)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        l.paywallStoreError,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: c.danger),
                      ),
                    ),
                  if (offer?.simulated ?? false)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        l.paywallFakeNote,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: c.muted),
                      ),
                    ),
                  const SizedBox(height: 4),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      TextButton(
                        onPressed: _buying || _restoring ? null : _restore,
                        style: TextButton.styleFrom(foregroundColor: c.ink),
                        child: Text(
                          l.settingsRestore,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (Env.termsUrl.isNotEmpty)
                        TextButton(
                          onPressed: () => launchUrl(Uri.parse(Env.termsUrl)),
                          style: TextButton.styleFrom(foregroundColor: c.ink2),
                          child: Text(l.paywallTerms),
                        ),
                      if (Env.privacyUrl.isNotEmpty)
                        TextButton(
                          onPressed: () => launchUrl(Uri.parse(Env.privacyUrl)),
                          style: TextButton.styleFrom(foregroundColor: c.ink2),
                          child: Text(l.paywallPrivacy),
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.title, required this.hint});

  final String title, hint;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<RotasColors>()!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: c.ink,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.check, size: 18, color: c.paper),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(hint, style: TextStyle(fontSize: 14, color: c.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
