import '../../../core/auth/auth_service.dart';
import '../../../l10n/app_localizations.dart';

String authErrorText(AppLocalizations l, AuthError e) => switch (e.code) {
  'invalid_credentials' => l.authErrorInvalid,
  'email_in_use' => l.authErrorEmailInUse,
  'weak_password' => l.authErrorWeak,
  'invalid_email' => l.authErrorEmail,
  'too_many_requests' => l.authErrorTooMany,
  'network' => l.authErrorNetwork,
  _ => l.authErrorUnknown,
};
