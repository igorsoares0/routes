import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:routesmobile/core/api/api_client.dart';
import 'package:routesmobile/core/map/pin_picker_map.dart';
import 'package:routesmobile/core/theme/rotas_theme.dart';
import 'package:routesmobile/features/review/presentation/review_screen.dart';
import 'package:routesmobile/features/routes/data/route_repository.dart';
import 'package:routesmobile/features/routes/data/routes_repository.dart';
import 'package:routesmobile/features/routes/domain/route_detail.dart';
import 'package:routesmobile/features/routes/domain/route_summary.dart';
import 'package:routesmobile/l10n/app_localizations.dart';

class FakeRepo extends RouteRepository {
  FakeRepo(this.detail) : super(ApiClient());
  RouteDetail detail;
  final patches = <String, Map<String, dynamic>>{};

  @override
  Future<RouteDetail> get(String id) async => detail;

  @override
  Future<Stop> patchStop(String stopId, Map<String, dynamic> body) async {
    patches[stopId] = body;
    detail = detail.copyWith(
      stops: [
        for (final s in detail.stops)
          s.id == stopId && body.containsKey('location')
              ? s.copyWith(
                  needsReview: false,
                  location: LonLat(
                    lon: (body['location'] as Map)['lon'] as double,
                    lat: (body['location'] as Map)['lat'] as double,
                  ),
                )
              : s,
      ],
    );
    return detail.stops.firstWhere((s) => s.id == stopId);
  }
}

class NoRoutes extends RoutesRepository {
  NoRoutes() : super(ApiClient());
  @override
  Future<List<RouteSummary>> list() async => [];
}

/// Mapa falso: um botão que "arrasta" o mapa 50 m para o leste.
Widget fakeMap({
  Key? key,
  required LonLat initial,
  required double zoom,
  required ValueChanged<LonLat> onCenterChanged,
}) => Center(
  key: key,
  child: TextButton(
    onPressed: () =>
        onCenterChanged(LonLat(lon: initial.lon + 0.0005, lat: initial.lat)),
    child: const Text('arrastar'),
  ),
);

const street = Stop(
  id: 'a',
  rawAddress: 'Travessa Oito s/n',
  label: 'Travessa Oito',
  district: 'Boa Vista',
  location: LonLat(lon: -51.15, lat: -29.77),
  geocodeSource: 'cnefe',
  geocodeConfidence: 0.4,
  needsReview: true,
);
const missing = Stop(
  id: 'b',
  rawAddress: 'Rua Que Nao Existe 10',
  needsReview: true,
);
const fine = Stop(
  id: 'c',
  rawAddress: 'Rua Boa 1',
  location: LonLat(lon: -51.1, lat: -29.7),
);

Widget app(FakeRepo repo) {
  final router = GoRouter(
    initialLocation: '/routes/r1',
    routes: [
      GoRoute(
        path: '/routes/:id',
        builder: (_, s) => Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => context.push('/routes/r1/review'),
              child: const Text('abrir revisão'),
            ),
          ),
        ),
        routes: [
          GoRoute(
            path: 'review',
            builder: (_, _) => const ReviewScreen(routeId: 'r1'),
          ),
        ],
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      routeRepositoryProvider.overrideWithValue(repo),
      routesRepositoryProvider.overrideWithValue(NoRoutes()),
      pinPickerBuilderProvider.overrideWithValue(fakeMap),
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

Future<void> open(WidgetTester tester, FakeRepo repo) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.6;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(app(repo));
  await tester.pumpAndSettle();
  await tester.tap(find.text('abrir revisão'));
  await tester.pumpAndSettle();
}

RouteDetail route(List<Stop> stops) =>
    RouteDetail(id: 'r1', name: 'Terça', status: 'draft', stops: stops);

void main() {
  testWidgets('confirma sem mover: grava a posição sem virar pino do usuário', (
    tester,
  ) async {
    final repo = FakeRepo(route([street, fine, missing]));
    await open(tester, repo);
    expect(find.text('1/2'), findsOneWidget); // só as duvidosas
    expect(find.text('Travessa Oito'), findsOneWidget);
    expect(
      find.textContaining('Achamos a rua, mas não o número'),
      findsOneWidget,
    );
    await tester.tap(find.text('Está certo'));
    await tester.pumpAndSettle();
    expect(repo.patches['a'], {
      'location': {'lon': -51.15, 'lat': -29.77},
      'pin_moved': false,
    });
    expect(find.text('2/2'), findsOneWidget);
  });

  testWidgets('arrastou o mapa: "Usar esta posição" grava o pino do usuário', (
    tester,
  ) async {
    final repo = FakeRepo(route([street]));
    await open(tester, repo);
    await tester.tap(find.text('arrastar'));
    await tester.pump();
    expect(find.text('Usar esta posição'), findsOneWidget);
    await tester.tap(find.text('Usar esta posição'));
    await tester.pumpAndSettle();
    expect(repo.patches['a']!['pin_moved'], true);
    expect(
      (repo.patches['a']!['location'] as Map)['lon'],
      closeTo(-51.1495, 1e-9),
    );
    // Era a última: volta e avisa
    expect(find.text('abrir revisão'), findsOneWidget);
    expect(find.text('Tudo conferido.'), findsOneWidget);
  });

  testWidgets('não encontrado: só confirma depois de arrastar', (tester) async {
    final repo = FakeRepo(route([missing]));
    await open(tester, repo);
    expect(find.text('Não encontrado'), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
    await tester.tap(find.text('arrastar'));
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
  });
}
