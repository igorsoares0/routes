import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'prefs.dart';

const _localeKey = 'app_locale';

/// Idioma do app (RF-05): null = o do celular. Escolha guardada no aparelho.
class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() {
    final code = ref.watch(prefsProvider).getString(_localeKey);
    return code == null ? null : Locale(code);
  }

  Future<void> set(Locale? locale) async {
    final prefs = ref.read(prefsProvider);
    if (locale == null) {
      await prefs.remove(_localeKey);
    } else {
      await prefs.setString(_localeKey, locale.languageCode);
    }
    state = locale;
  }
}

final localeProvider = NotifierProvider<LocaleController, Locale?>(
  LocaleController.new,
);

/// Idioma efetivo em formato da API ("pt-BR" | "en" | "es").
String apiLocale(Locale? chosen) {
  final code = (chosen ?? PlatformDispatcher.instance.locale).languageCode;
  return switch (code) {
    'pt' => 'pt-BR',
    'es' => 'es',
    _ => 'en',
  };
}
