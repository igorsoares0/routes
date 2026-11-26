import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:routesmobile/core/api/api_client.dart';
import 'package:routesmobile/core/theme/rotas_theme.dart';
import 'package:routesmobile/features/routes/data/route_repository.dart';
import 'package:routesmobile/features/routes/data/routes_repository.dart';
import 'package:routesmobile/features/routes/domain/route_detail.dart';
import 'package:routesmobile/features/routes/domain/route_summary.dart';
import 'package:routesmobile/features/routes/presentation/route_screen.dart';
import 'package:routesmobile/features/stops/presentation/paste_stops_screen.dart';
import 'package:routesmobile/l10n/app_localizations.dart';

class FakeRouteRepo extends RouteRepository {
  FakeRouteRepo(this.detail) : super(ApiClient());

  RouteDetail detail;
  final added = <List<String>>[];
  final patches = <String, Map<String, dynamic>>{};
  final deleted = <String>[];

  @override
  Future<RouteDetail> get(String id) async => detail;

  @override
  Future<AddSummary> addStops(String routeId, List<String> addresses) async {
    added.add(addresses);
    detail = detail.copyWith(
      stops: [
        ...detail.stops,
        for (final (i, a) in addresses.indexed)
          Stop(
            id: 'new$i',
            rawAddress: a,
            location: const LonLat(lon: 0, lat: 0),
          ),
      ],
    );
    return AddSummary(
      entries: addresses.length,
      stops: addresses.length,
      grouped: 0,
    );
  }

  @override
  Future<Stop> patchStop(String stopId, Map<String, dynamic> body) async {
    patches[stopId] = body;
    return detail.stops.firstWhere((s) => s.id == stopId);
  }

  @override
  Future<void> deleteStop(String stopId) async {
    deleted.add(stopId);
    detail = detail.copyWith(
      stops: [
        for (final s in detail.stops)
          if (s.id != stopId) s,
      ],
    );
  }
}

class EmptyRoutesRepo extends RoutesRepository {
  EmptyRoutesRepo() : super(ApiClient());
  @override
  Future<List<RouteSummary>> list() async => [];
}

const _flores = Stop(
  id: 's1',
  rawAddress: 'rua das flores 100 ap 302',
  label: 'Rua das Flores, 100',
  district: 'Centro',
  complements: ['ap 302', 'ap 101'],
  packageCount: 2,
  location: LonLat(lon: -51.15, lat: -29.77),
  timeWindowStart: '14:00:00',
  timeWindowEnd: '15:00:00',
);
const _duvida = Stop(
  id: 's2',
  rawAddress: 'Rua Dois 160',
  label: 'Rua Dois, 160',
  location: LonLat(lon: -51.1, lat: -29.8),
  needsReview: true,
);

Widget app(FakeRouteRepo repo) {
  final router = GoRouter(
    initialLocation: '/routes/r1',
    routes: [
      GoRoute(
        path: '/routes/:id',
        builder: (_, s) => RouteScreen(routeId: s.pathParameters['id']!),
        routes: [
          GoRoute(path: 'paste', builder: (_, _) => const PasteStopsScreen()),
          GoRoute(
            path: 'configure',
            builder: (_, _) => const Text('configurar'),
          ),
        ],
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      routeRepositoryProvider.overrideWithValue(repo),
      routesRepositoryProvider.overrideWithValue(EmptyRoutesRepo()),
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

RouteDetail detail(List<Stop> stops) =>
    RouteDetail(id: 'r1', name: 'Rota de terça', status: 'draft', stops: stops);

void main() {
  testWidgets('mostra paradas com bairro, pacotes, complementos e janela', (
    tester,
  ) async {
    await tester.pumpWidget(app(FakeRouteRepo(detail([_flores, _duvida]))));
    await tester.pumpAndSettle();
    expect(find.text('Rota de terça'), findsOneWidget);
    expect(find.text('Rua das Flores, 100'), findsOneWidget);
    expect(find.text('Centro'), findsOneWidget);
    expect(find.text('2 pacotes'), findsOneWidget);
    expect(find.text('ap 302'), findsOneWidget);
    expect(find.text('14:00–15:00'), findsOneWidget);
    // Aviso de conferência e a linha marcada
    expect(find.text('1 endereço para conferir. '), findsNothing);
    expect(find.textContaining('1 endereço para conferir.'), findsOneWidget);
    expect(find.text('Posição aproximada · conferir'), findsOneWidget);
    expect(find.text('Continuar com 2 paradas'), findsOneWidget);
  });

  testWidgets('adiciona um endereço digitado', (tester) async {
    final repo = FakeRouteRepo(detail([]));
    await tester.pumpWidget(app(repo));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nenhuma parada ainda'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Av. Unisinos 950');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(repo.added.single, ['Av. Unisinos 950']);
    expect(find.text('Av. Unisinos 950'), findsOneWidget);
  });

  testWidgets('colar lista devolve as linhas e mostra o resumo', (
    tester,
  ) async {
    final repo = FakeRouteRepo(detail([]));
    await tester.pumpWidget(app(repo));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Colar lista'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      '1) Rua A 1\n\n2) Rua B 2\n  \n3) Rua C 3',
    );
    await tester.pump();
    expect(find.text('3 linhas'), findsOneWidget);
    await tester.tap(find.text('Adicionar 3 endereços'));
    await tester.pumpAndSettle();
    expect(repo.added.single, ['1) Rua A 1', '2) Rua B 2', '3) Rua C 3']);
    expect(find.text('3 linhas viraram 3 paradas.'), findsOneWidget);
  });

  testWidgets('editar pacotes manda só o que mudou', (tester) async {
    final repo = FakeRouteRepo(detail([_flores]));
    await tester.pumpWidget(app(repo));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rua das Flores, 100'));
    await tester.pumpAndSettle();
    expect(find.text('Editar parada'), findsOneWidget);
    expect(find.text('Separar em 2 paradas'), findsOneWidget);
    await tester.ensureVisible(find.byTooltip('Mais'));
    await tester.tap(find.byTooltip('Mais'));
    await tester.pump();
    await tester.ensureVisible(find.text('Salvar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(repo.patches['s1'], {'package_count': 3});
  });

  testWidgets('remover parada', (tester) async {
    final repo = FakeRouteRepo(detail([_flores, _duvida]));
    await tester.pumpWidget(app(repo));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remover').last);
    await tester.pumpAndSettle();
    expect(repo.deleted, ['s2']);
    expect(find.text('Rua Dois, 160'), findsNothing);
  });

  test('lista grande: espera o job terminar', () async {
    final api = _JobApi();
    final repo = RouteRepository(api, pollEvery: Duration.zero);
    final summary = await repo.addStops('r1', List.filled(60, 'Rua X 1'));
    expect(summary.entries, 60);
    expect(api.polls, 2);
  });
}

/// API falsa: o POST de paradas vira job; o job fica pronto na segunda consulta.
class _JobApi extends ApiClient {
  int polls = 0;

  @override
  Future<T> post<T>(String path, {Object? data}) async =>
      {'job_id': 7, 'status': 'queued'} as T;

  @override
  Future<T> get<T>(String path) async {
    polls++;
    return (polls < 2
            ? {'id': 7, 'status': 'running'}
            : {
                'id': 7,
                'status': 'done',
                'result': {'entries': 60, 'stops': 1, 'grouped': 59},
              })
        as T;
  }
}
