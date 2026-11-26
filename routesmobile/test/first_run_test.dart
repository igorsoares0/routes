import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:routesmobile/core/api/api_client.dart';
import 'package:routesmobile/core/location/location_service.dart';
import 'package:routesmobile/core/prefs.dart';
import 'package:routesmobile/features/routes/data/routes_repository.dart';
import 'package:routesmobile/features/routes/domain/route_summary.dart';
import 'package:routesmobile/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:routesmobile/core/auth/auth_service.dart';

import 'package:routesmobile/features/settings/data/me_repository.dart';

import 'fake_auth.dart';
import 'fake_me.dart';
import 'fake_location.dart';

class NoRoutes extends RoutesRepository {
  NoRoutes([this.routes = const []]) : super(ApiClient());
  final List<RouteSummary> routes;
  @override
  Future<List<RouteSummary>> list() async => routes;
}

Future<Widget> start(
  Map<String, Object> stored,
  FakeLocation loc, {
  FakeAuth? auth,
  FakeMe? me,
  List<RouteSummary>? routes,
}) async {
  // Celular em português (o padrão dos testes é inglês).
  TestWidgetsFlutterBinding.instance.platformDispatcher.localesTestValue = [
    const Locale('pt', 'BR'),
  ];
  SharedPreferences.setMockInitialValues(stored);
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [
      prefsProvider.overrideWithValue(prefs),
      routesRepositoryProvider.overrideWithValue(NoRoutes(routes ?? [])),
      meRepositoryProvider.overrideWithValue(me ?? FakeMe()),
      locationServiceProvider.overrideWithValue(loc),
      authServiceProvider.overrideWithValue(
        auth ?? FakeAuth(user: FakeAuth.driver),
      ),
    ],
    child: const RotasApp(),
  );
}

void main() {
  setUpAll(() => initializeDateFormatting());

  testWidgets('primeira abertura: explica a localização; "Agora não" segue', (
    tester,
  ) async {
    final loc = FakeLocation();
    await tester.pumpWidget(await start({}, loc));
    await tester.pumpAndSettle();
    expect(find.text('Permitir localização'), findsOneWidget);
    await tester.tap(find.text('Agora não'));
    await tester.pumpAndSettle();
    expect(loc.requests, 0);
    expect(find.byIcon(Icons.add), findsOneWidget); // "Minhas rotas"
  });

  testWidgets('aberturas seguintes vão direto para Minhas rotas', (
    tester,
  ) async {
    await tester.pumpWidget(
      await start({permissionIntroShownKey: true}, FakeLocation()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Permitir localização'), findsNothing);
  });
}
