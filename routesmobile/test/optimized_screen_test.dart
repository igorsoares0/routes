import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:routesmobile/core/api/api_client.dart';
import 'package:routesmobile/core/format/clock.dart';
import 'package:routesmobile/core/map/route_map_view.dart';
import 'package:routesmobile/core/theme/rotas_theme.dart';
import 'package:routesmobile/features/optimize/presentation/optimized_screen.dart';
import 'package:routesmobile/features/optimize/presentation/out_of_route_screen.dart';
import 'package:routesmobile/features/optimize/presentation/reorder_screen.dart';
import 'package:routesmobile/features/routes/data/route_repository.dart';
import 'package:routesmobile/features/routes/data/routes_repository.dart';
import 'package:routesmobile/features/routes/domain/route_detail.dart';
import 'package:routesmobile/features/routes/domain/route_summary.dart';
import 'package:routesmobile/features/run/data/run_repository.dart';
import 'package:routesmobile/l10n/app_localizations.dart';

import 'fake_run.dart';

class FakeRepo extends RouteRepository {
  FakeRepo(this.detail) : super(ApiClient());
  RouteDetail detail;
  List<String>? order;
  final patches = <String, Map<String, dynamic>>{};

  @override
  Future<RouteDetail> get(String id) async => detail;

  @override
  Future<RouteDetail> setOrder(String id, List<String> stopIds) async {
    order = stopIds;
    return detail;
  }

  @override
  Future<Stop> patchStop(String stopId, Map<String, dynamic> body) async {
    patches[stopId] = body;
    return detail.stops.firstWhere((s) => s.id == stopId);
  }
}

class NoRoutes extends RoutesRepository {
  NoRoutes() : super(ApiClient());
  @override
  Future<List<RouteSummary>> list() async => [];
}

Widget fakeMap({
  Key? key,
  required RouteDetail route,
  required double bottomInset,
  Stop? focus,
  bool run = false,
}) => Container(
  key: key,
  color: Colors.grey,
  child: Text('foco: ${focus?.id ?? '-'}'),
);

const p = LonLat(lon: -51.15, lat: -29.77);
RouteDetail optimized({String status = 'optimized'}) => RouteDetail(
  id: 'r1',
  name: 'Terça',
  status: status,
  departureAt: '2026-11-25T08:00:00-03:00',
  start: p,
  startAddress: 'Rua Independência 100',
  endMode: 'return',
  totalDistanceM: 20000,
  totalDurationS: 4260, // 1h11
  originalDistanceM: 27600,
  stops: const [
    Stop(
      id: 'a',
      rawAddress: 'x',
      label: 'Avenida Unisinos, 950',
      district: 'Cristo Rei',
      location: p,
      sequence: 2,
      eta: '2026-11-25T08:31:00-03:00',
    ),
    Stop(
      id: 'b',
      rawAddress: 'y',
      label: 'Rua Independência, 1234',
      district: 'Centro',
      location: p,
      sequence: 1,
      eta: '2026-11-25T08:12:00-03:00',
      packageCount: 2,
    ),
    Stop(
      id: 'c',
      rawAddress: 'Rua Scharlau 300',
      location: p,
      timeWindowStart: '06:00:00',
      timeWindowEnd: '07:00:00',
    ),
    Stop(id: 'd', rawAddress: 'Rua Que Nao Existe 10', needsReview: true),
  ],
  legs: const [
    Leg(idx: 0, toStopId: 'b', polyline6: '', distanceM: 1200, durationS: 300),
  ],
  unassigned: const [Unassigned(stopId: 'c', reason: 'time_window')],
); // fmt: skip

Widget app(
  FakeRepo repo, {
  String at = '/routes/r1/optimized',
  FakeRunRepository? run,
}) {
  final router = GoRouter(
    initialLocation: at,
    routes: [
      GoRoute(path: '/', builder: (_, _) => const Text('minhas rotas')),
      GoRoute(
        path: '/routes/:id',
        builder: (_, _) => const Text('editar paradas'),
        routes: [
          GoRoute(
            path: 'optimized',
            builder: (_, _) => const OptimizedScreen(routeId: 'r1'),
          ),
          GoRoute(
            path: 'out',
            builder: (_, _) => const OutOfRouteScreen(routeId: 'r1'),
          ),
          GoRoute(
            path: 'reorder',
            builder: (_, _) => const ReorderScreen(routeId: 'r1'),
          ),
          GoRoute(path: 'review', builder: (_, _) => const Text('revisão')),
          GoRoute(path: 'run', builder: (_, _) => const Text('execução')),
        ],
      ),
    ],
  ); // fmt: skip
  return ProviderScope(
    overrides: [
      routeRepositoryProvider.overrideWithValue(repo),
      routesRepositoryProvider.overrideWithValue(NoRoutes()),
      routeMapBuilderProvider.overrideWithValue(fakeMap),
      if (run != null) runRepositoryProvider.overrideWithValue(run),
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

Future<void> tall(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.6;
  addTearDown(tester.view.reset);
}

void main() {
  test('relógio no fuso da rota', () {
    expect(clockOf('2026-11-25T08:12:00-03:00'), '08:12');
    expect(clockPlus('2026-11-25T08:00:00-03:00', 4260), '09:11');
    expect(clockPlus('2026-11-25T23:30:00-03:00', 3600), '00:30');
    expect(formatDuration(4260), '1h11');
    expect(formatDuration(2700), '45 min');
  });

  testWidgets('totais, economia, ordem e horários', (tester) async {
    await tall(tester);
    await tester.pumpWidget(app(FakeRepo(optimized())));
    await tester.pumpAndSettle();
    expect(find.text('20,0 km', findRichText: true), findsOneWidget);
    expect(find.text('1h11'), findsOneWidget);
    expect(find.text('09:11'), findsOneWidget); // término
    expect(find.text('−7,6 km'), findsOneWidget);
    // Ordem otimizada: b (1) antes de a (2), com horários
    final b = tester.getTopLeft(find.text('Rua Independência, 1234'));
    final a = tester.getTopLeft(find.text('Avenida Unisinos, 950'));
    expect(b.dy, lessThan(a.dy));
    expect(find.text('08:12'), findsOneWidget);
    expect(find.text('08:31'), findsOneWidget);
    expect(find.text('2 pacotes'), findsOneWidget);
    expect(find.textContaining('2 paradas ficaram de fora.'), findsOneWidget);
    // Tocar na parada centraliza o mapa nela
    await tester.ensureVisible(find.text('Avenida Unisinos, 950'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Avenida Unisinos, 950'));
    await tester.pump();
    expect(find.text('foco: a'), findsOneWidget);
  });

  testWidgets('iniciar rota guarda no celular e abre a execução', (
    tester,
  ) async {
    await tall(tester);
    final run = FakeRunRepository(optimized());
    await tester.pumpWidget(app(FakeRepo(optimized()), run: run));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Iniciar rota'));
    await tester.pumpAndSettle();
    expect(find.text('execução'), findsOneWidget);
    expect(run.saved, isNotNull);
    expect(run.current!.status, 'in_progress');
  });

  testWidgets('rota mudou depois de otimizar: avisa para reotimizar', (
    tester,
  ) async {
    await tall(tester);
    await tester.pumpWidget(app(FakeRepo(optimized(status: 'draft'))));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('A rota mudou depois de otimizar.'),
      findsOneWidget,
    );
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  testWidgets('fora da rota: janela e sem pino, com as ações certas', (
    tester,
  ) async {
    await tall(tester);
    final repo = FakeRepo(optimized());
    await tester.pumpWidget(app(repo, at: '/routes/r1/out'));
    await tester.pumpAndSettle();
    expect(find.text('Fora da rota'), findsOneWidget);
    expect(find.textContaining('Janela 06:00–07:00'), findsOneWidget);
    expect(find.textContaining('Ainda sem posição no mapa'), findsOneWidget);
    await tester.tap(find.text('Tirar a janela'));
    await tester.pumpAndSettle();
    expect(repo.patches['c'], {
      'time_window_start': null,
      'time_window_end': null,
    });
    await tester.tap(find.text('Colocar o pino'));
    await tester.pumpAndSettle();
    expect(find.text('revisão'), findsOneWidget);
  });

  testWidgets('reordenar à mão manda a nova ordem', (tester) async {
    await tall(tester);
    final repo = FakeRepo(optimized());
    await tester.pumpWidget(app(repo, at: '/routes/r1/reorder'));
    await tester.pumpAndSettle();
    expect(find.text('Rua Independência, 1234'), findsOneWidget);
    await tester.tap(find.text('Salvar ordem'));
    await tester.pumpAndSettle();
    expect(repo.order, ['b', 'a']);
  });
}
