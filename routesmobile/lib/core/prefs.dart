import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferências guardadas no aparelho. Carregadas no main() antes do app abrir.
final prefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sobrescrito no main()'),
);

const permissionIntroShownKey = 'location_intro_shown';
