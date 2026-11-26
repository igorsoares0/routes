import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:routesmobile/core/api/api_client.dart';
import 'package:routesmobile/core/api/api_error.dart';
import 'package:routesmobile/core/theme/rotas_theme.dart';
import 'package:routesmobile/features/routes/data/routes_repository.dart';
import 'package:routesmobile/features/routes/domain/route_summary.dart';
import 'package:routesmobile/features/routes/presentation/routes_screen.dart';
import 'package:routesmobile/core/auth/auth_service.dart';
import 'package:routesmobile/l10n/app_localizations.dart';

import 'package:routesmobile/features/settings/data/me_repository.dart';

import 'fake_auth.dart';
import 'fake_me.dart';

class FakeRepo extends RoutesRepository {
  FakeRepo(this.routes) : super(ApiClient());

  List<RouteSummary> routes;
  Object? failWith;
  final created = <String>[];

  @override
  Future<List<RouteSummary>> list() async {
    if (failWith != null) throw failWith!;
    return routes;
  }

  @override
  Future<String> create(String name) async {
    created.add(name);
    return 'new-id';
  }

  @override
  Future<void> delete(String id) async => routes = [
    for (final r in routes)
      if (r.id != id) r,
  ];
}

RouteSummary route(String id, String name, String status, {int? km}) =>
    RouteSummary(
      id: id,
      name: name,
      status: status,
      stopCount: 12,
      totalDistanceM: km,
      createdAt: DateTime(2026, 11, 24, 9),
    );

Widget app(FakeRepo repo, {Locale locale = const Locale('pt')}) {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const RoutesScreen()),
      GoRoute(
        path: '/routes/:id',
        builder: (_, s) => Text('rota ${s.pathParameters['id']}'),
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      routesRepositoryProvider.overrideWithValue(repo),
      authServiceProvider.overrideWithValue(FakeAuth(user: FakeAuth.driver)),
      meRepositoryProvider.overrideWithValue(FakeMe()),
    ],
    child: MaterialApp.router(
      theme: buildRotasTheme(Brightness.light),
      locale: locale,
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

void main() {
  setUpAll(() => initializeDateFormatting());

  testWidgets('vazio: explica como começar e oferece criar', (tester) async {
    await tester.pumpWidget(app(FakeRepo([])));
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma rota por aqui.'), findsOneWidget);
    expect(find.text('Criar primeira rota'), findsOneWidget);
  });

  testWidgets('lista: nome, paradas, distância e status', (tester) async {
    await tester.pumpWidget(
      app(
        FakeRepo([
          route('a', 'Rota de amanhã', 'draft'),
          route('b', 'Segunda', 'optimized', km: 41200),
        ]),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Rota de amanhã'), findsOneWidget);
    expect(find.text('12 paradas · ainda não otimizada'), findsOneWidget);
    expect(find.text('12 paradas · 41,2 km'), findsOneWidget);
    expect(find.text('Rascunho'), findsOneWidget);
    expect(find.text('Otimizada'), findsOneWidget);
    expect(find.text('Nova rota'), findsOneWidget);
  });

  testWidgets('criar rota abre a rota nova', (tester) async {
    final repo = FakeRepo([]);
    await tester.pumpWidget(app(repo));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Criar primeira rota'));
    await tester.pumpAndSettle();
    expect(repo.created.single, startsWith('Rota de '));
    expect(find.text('rota new-id'), findsOneWidget);
  });

  testWidgets('sem conexão: mensagem e tentar de novo', (tester) async {
    final repo = FakeRepo([])..failWith = ApiError('network_error');
    await tester.pumpWidget(app(repo));
    await tester.pumpAndSettle();
    expect(find.textContaining('Sem conexão'), findsOneWidget);

    repo.failWith = null;
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma rota por aqui.'), findsOneWidget);
  });

  testWidgets('excluir pede confirmação e tira da lista', (tester) async {
    final repo = FakeRepo([route('a', 'Rota de amanhã', 'draft')]);
    await tester.pumpWidget(app(repo));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Mais ações'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    expect(find.text('Excluir “Rota de amanhã”?'), findsOneWidget);
    await tester.tap(find.text('Excluir').last);
    await tester.pumpAndSettle();
    expect(find.text('Rota de amanhã'), findsNothing);
  });

  testWidgets('em inglês e espanhol', (tester) async {
    for (final (locale, title) in [
      (const Locale('en'), 'No routes here yet.'),
      (const Locale('es'), 'Todavía no hay rutas.'),
    ]) {
      await tester.pumpWidget(app(FakeRepo([]), locale: locale));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
    }
  });
}
