import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:routesmobile/core/api/api_client.dart';
import 'package:routesmobile/core/theme/rotas_theme.dart';
import 'package:routesmobile/features/location/presentation/permission_screen.dart';
import 'package:routesmobile/features/optimize/presentation/configure_screen.dart';
import 'package:routesmobile/features/optimize/presentation/optimizing_screen.dart';
import 'package:routesmobile/features/routes/data/route_repository.dart';
import 'package:routesmobile/features/routes/data/routes_repository.dart';
import 'package:routesmobile/features/routes/domain/route_detail.dart';
import 'package:routesmobile/features/routes/domain/route_summary.dart';
import 'package:routesmobile/l10n/app_localizations.dart';
import 'package:routesmobile/core/location/location_service.dart';
import 'package:routesmobile/core/prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_location.dart';

class FakeRepo extends RouteRepository {
  FakeRepo(this.detail) : super(ApiClient());
  RouteDetail detail;
  final patches = <Map<String, dynamic>>[];
  List<String> statuses = ['running', 'done'];
  int optimizeCalls = 0, cancels = 0;

  @override
  Future<RouteDetail> get(String id) async => detail;

  @override
  Future<RouteDetail> patch(String id, Map<String, dynamic> body) async {
    patches.add(body);
    if (body.containsKey('start_address')) {
      detail = detail.copyWith(
        start: const LonLat(lon: -51.15, lat: -29.76),
        startAddress: body['start_address'] as String,
      );
    }
    if (body.containsKey('end_mode')) {
      detail = detail.copyWith(endMode: body['end_mode'] as String);
    }
    return detail;
  }

  @override
  Future<int> optimize(String id, {LonLat? from}) async {
    optimizeCalls++;
    return 42;
  }

  @override
  Future<String> jobStatus(int jobId) async =>
      statuses.length > 1 ? statuses.removeAt(0) : statuses.first;

  @override
  Future<void> cancelJob(int jobId) async => cancels++;
}

class NoRoutes extends RoutesRepository {
  NoRoutes() : super(ApiClient());
  @override
  Future<List<RouteSummary>> list() async => [];
}

const stops = [
  Stop(
    id: 'a',
    rawAddress: 'Rua A 1',
    packageCount: 3,
    timeWindowStart: '09:00:00',
  ),
  Stop(id: 'b', rawAddress: 'Rua B 2'),
];

Widget app(
  FakeRepo repo,
  String initial, {
  FakeLocation? location,
  SharedPreferences? prefs,
}) {
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(
        path: '/routes/:id/configure',
        builder: (_, s) => ConfigureScreen(routeId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/routes/:id/optimizing',
        builder: (_, s) => OptimizingScreen(
          routeId: s.pathParameters['id']!,
          jobId: int.parse(s.uri.queryParameters['job']!),
          pollEvery: const Duration(milliseconds: 10),
        ),
      ),
      GoRoute(
        path: '/routes/:id/optimized',
        builder: (_, _) => const Text('rota otimizada'),
      ),
      GoRoute(
        path: '/location-permission',
        builder: (_, _) => const PermissionScreen(),
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      routeRepositoryProvider.overrideWithValue(repo),
      routesRepositoryProvider.overrideWithValue(NoRoutes()),
      locationServiceProvider.overrideWithValue(location ?? FakeLocation()),
      if (prefs != null) prefsProvider.overrideWithValue(prefs),
    ],
    child: MaterialApp.router(
      theme: buildRotasTheme(Brightness.light),
      locale: const Locale('pt'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

RouteDetail route() =>
    const RouteDetail(id: 'r1', name: 'Terça', status: 'draft', stops: stops);

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}

void main() {
  testWidgets('configurar: sem partida não otimiza; escolhe e otimiza', (
    tester,
  ) async {
    final repo = FakeRepo(route());
    await tester.pumpWidget(app(repo, '/routes/r1/configure'));
    await tester.pumpAndSettle();
    expect(find.text('Antes de sair'), findsOneWidget);
    expect(find.text('Escolha a partida para otimizar.'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    // Resumo: 2 paradas, 4 pacotes, 1 com horário
    expect(find.text('4'), findsOneWidget);

    await tester.tap(find.text('Escolher partida'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Digitar endereço'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Rua Independência 100');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(repo.patches.last, {'start_address': 'Rua Independência 100'});
    expect(find.text('Rua Independência 100'), findsOneWidget);

    await tester.tap(find.text('Voltar ao início'));
    await tester.pumpAndSettle();
    expect(repo.patches.last, {'end_mode': 'return'});

    await tester.tap(find.text('Otimizar rota'));
    await settle(tester);
    expect(repo.optimizeCalls, 1);
    expect(find.text('Achando a melhor ordem para 2 paradas.'), findsOneWidget);
    expect(find.text('Encaixando janelas de horário…'), findsOneWidget);
  });

  testWidgets('otimizando: quando o job termina, oferece ver a rota', (
    tester,
  ) async {
    final repo = FakeRepo(route());
    await tester.pumpWidget(app(repo, '/routes/r1/optimizing?job=42'));
    await settle(tester);
    expect(find.text('Pronto · ver a rota'), findsOneWidget);
    await tester.tap(find.text('Pronto · ver a rota'));
    await settle(tester);
    expect(find.text('rota otimizada'), findsOneWidget);
  });

  testWidgets('otimizando: falha mostra tentar de novo', (tester) async {
    final repo = FakeRepo(route())..statuses = ['failed'];
    await tester.pumpWidget(app(repo, '/routes/r1/optimizing?job=42'));
    await settle(tester);
    expect(find.textContaining('Não deu para otimizar'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsOneWidget);
  });

  testWidgets('otimizando: cancelar avisa o servidor e volta', (tester) async {
    final repo = FakeRepo(route())..statuses = ['running'];
    await tester.pumpWidget(app(repo, '/routes/r1/optimizing?job=42'));
    await settle(tester);
    await tester.tap(find.text('Cancelar'));
    await settle(tester);
    expect(repo.cancels, 1);
    expect(find.text('Antes de sair'), findsOneWidget);
  });

  testWidgets('partida: com permissão, usa a localização sozinho', (
    tester,
  ) async {
    final repo = FakeRepo(route());
    await tester.pumpWidget(
      app(
        repo,
        '/routes/r1/configure',
        location: FakeLocation(access: LocationAccess.granted),
      ),
    ); // fmt: skip
    await tester.pumpAndSettle();
    expect(repo.patches.single, {
      'start': {'lon': -51.1477, 'lat': -29.7604},
    });
  });

  testWidgets('partida: sem permissão, explica, pede e usa', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = FakeRepo(route());
    final loc = FakeLocation();
    await tester.pumpWidget(
      app(repo, '/routes/r1/configure', location: loc, prefs: prefs),
    );
    await tester.pumpAndSettle();
    expect(repo.patches, isEmpty); // não pede permissão sozinho
    await tester.tap(find.text('Escolher partida'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Usar minha localização'));
    await tester.pumpAndSettle();
    expect(find.text('Sua localização, só com o app aberto.'), findsOneWidget);
    await tester.tap(find.text('Permitir localização'));
    await tester.pumpAndSettle();
    expect(loc.requests, 1);
    expect(repo.patches.single.keys, ['start']);
    expect(prefs.getBool(permissionIntroShownKey), true);
  });

  testWidgets('partida: bloqueada de vez oferece abrir os ajustes', (
    tester,
  ) async {
    final repo = FakeRepo(route());
    final loc = FakeLocation(access: LocationAccess.deniedForever);
    await tester.pumpWidget(app(repo, '/routes/r1/configure', location: loc));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Escolher partida'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Usar minha localização'));
    await tester.pumpAndSettle();
    expect(find.textContaining('bloqueada'), findsOneWidget);
    await tester.tap(find.text('Abrir ajustes'));
    expect(loc.settingsOpened, 1);
  });
}
