import '../../l10n/app_localizations.dart';
import 'api_error.dart';

/// Código de erro da API (doc §14) → texto para o motorista, no idioma do app.
String apiErrorText(AppLocalizations l, Object error) {
  if (error is! ApiError) return l.errorGeneric;
  return switch (error.code) {
    'network_error' => l.errorNetwork,
    'route_too_large' => l.errorRouteTooLarge,
    'invalid_state' || 'route_busy' => l.errorInvalidState,
    'geocoder_budget_exceeded' || 'geocoder_unavailable' => l.errorBudget,
    'validation_error' => l.errorValidation,
    'plan_limit_stops' || 'plan_limit_optimizations' => l.errorPlanLimit,
    _ => l.errorGeneric,
  };
}
