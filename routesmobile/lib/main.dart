import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/router.dart';
import 'core/locale.dart';
import 'core/prefs.dart';
import 'core/theme/rotas_theme.dart';
import 'features/run/data/sync_service.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // Android: lê android/app/google-services.json
  await initializeDateFormatting(); // datas em pt, en e es (intl)
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [prefsProvider.overrideWithValue(prefs)],
  );
  // Fila de ações feitas sem sinal: envia sempre que der (doc §15).
  container.read(syncServiceProvider).start();
  runApp(
    UncontrolledProviderScope(container: container, child: const RotasApp()),
  );
}

class RotasApp extends ConsumerWidget {
  const RotasApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildRotasTheme(Brightness.light),
      darkTheme: buildRotasTheme(Brightness.dark),
      // Escuro segue o sistema (guia: execução à noite). As telas usam só RotasColors.
      themeMode: ThemeMode.system,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: ref.watch(localeProvider),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
