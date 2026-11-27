import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_error.dart';
import '../../../core/api/api_error_text.dart';
import '../../../l10n/app_localizations.dart';

/// A API recusou por limite do plano grátis (402, doc §14): o app abre o paywall.
bool isPlanLimit(Object e) =>
    e is ApiError &&
    (e.code == 'plan_limit_stops' || e.code == 'plan_limit_optimizations');

/// Abre o paywall. true = a pessoa virou Pro.
Future<bool> openPaywall(
  BuildContext context, {
  String reason = 'stops',
}) async =>
    await GoRouter.of(context).push<bool>('/paywall?reason=$reason') == true;

/// Erro da API numa tela: limite do plano abre o paywall; os outros viram mensagem.
void showApiError(BuildContext context, Object e) {
  if (isPlanLimit(e)) {
    final code = (e as ApiError).code;
    openPaywall(
      context,
      reason: code == 'plan_limit_optimizations' ? 'optimizations' : 'stops',
    );
    return;
  }
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(apiErrorText(AppLocalizations.of(context), e))),
  );
}
