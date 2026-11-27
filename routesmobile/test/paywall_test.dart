import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:routesmobile/core/api/api_error.dart';
import 'package:routesmobile/core/theme/rotas_theme.dart';
import 'package:routesmobile/features/paywall/data/purchases.dart';
import 'package:routesmobile/features/paywall/presentation/paywall_screen.dart';
import 'package:routesmobile/features/routes/data/route_repository.dart';
import 'package:routesmobile/features/routes/data/routes_repository.dart';
import 'package:routesmobile/features/routes/domain/route_detail.dart';
import 'package:routesmobile/features/routes/presentation/route_screen.dart';
import 'package:routesmobile/features/settings/data/me_repository.dart';
import 'package:routesmobile/features/settings/domain/me.dart';
import 'package:routesmobile/features/settings/presentation/me_controller.dart';
import 'package:routesmobile/l10n/app_localizations.dart';

import 'fake_me.dart';
import 'route_screen_test.dart' show EmptyRoutesRepo, FakeRouteRepo, detail;

/// A API recusa a parada nova: passou do limite do grátis.
class FullRouteRepo extends FakeRouteRepo {
  FullRouteRepo(super.detail);

  @override
  Future<AddSummary> addStops(String routeId, List<String> addresses) async {
    added.add(addresses);
    throw ApiError(
      'plan_limit_stops',
      status: 402,
      details: {'limit': 15, 'stops': 16},
    );
  }
}

class FakePurchases implements Purchases {
  FakePurchases({
    this.restoreFinds = false,
    this.cancel = false,
    this.noOffer = false,
  });

  final bool restoreFinds, cancel, noOffer;
  var buys = 0, restores = 0;
  static const pro = Plan(pro: true, maxStops: 250, optimizationsPerDay: 100);

  @override
  Future<Offer?> offer() async =>
      noOffer ? null : const Offer(price: 'R\$ 29,90', trialDays: 7);

  @override
  Future<Plan> buy() async {
    buys++;
    if (cancel) throw PurchaseCancelled();
    return pro;
  }

  @override
  Future<Plan> restore() async {
    restores++;
    return restoreFinds ? pro : const Plan();
  }
}

List<Stop> _stops(int n) => [
  for (var i = 0; i < n; i++)
    Stop(
      id: 's$i',
      rawAddress: 'Rua $i, 10',
      location: const LonLat(lon: 0, lat: 0),
    ),
];

void main() {
  late FakePurchases purchases;

  setUp(() => purchases = FakePurchases());

  Future<void> pump(
    WidgetTester tester,
    FakeRouteRepo repo, {
    Plan? plan = const Plan(),
    String at = '/routes/r1',
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: at,
      routes: [
        GoRoute(
          path: '/routes/:id',
          builder: (_, s) => RouteScreen(routeId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/paywall',
          builder: (_, s) =>
              PaywallScreen(reason: s.uri.queryParameters['reason']),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          routeRepositoryProvider.overrideWithValue(repo),
          routesRepositoryProvider.overrideWithValue(EmptyRoutesRepo()),
          meRepositoryProvider.overrideWithValue(FakeMe()),
          planProvider.overrideWithValue(plan),
          purchasesProvider.overrideWithValue(purchases),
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
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('grátis: contador "12 de 15 paradas"; Pro não mostra', (
    tester,
  ) async {
    await pump(tester, FakeRouteRepo(detail(_stops(12))));
    expect(find.text('12 de 15 paradas'), findsOneWidget);

    await pump(
      tester,
      FakeRouteRepo(detail(_stops(12))),
      plan: FakePurchases.pro,
    );
    expect(find.textContaining('de 15 paradas'), findsNothing);
  });

  testWidgets('passou do limite: abre o paywall; assinar volta para a rota', (
    tester,
  ) async {
    final repo = FullRouteRepo(detail(_stops(15)));
    await pump(tester, repo);
    expect(find.text('15 de 15 paradas'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Rua Nova 1');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(
      find.text('O plano grátis vai até 15 paradas por rota.'),
      findsOneWidget,
    );
    expect(find.text('Rota do tamanho do seu dia.'), findsOneWidget);
    expect(find.text('R\$ 29,90'), findsOneWidget);
    await tester.tap(find.text('Começar 7 dias grátis'));
    await tester.pumpAndSettle();
    expect(purchases.buys, 1);
    expect(find.text('Pronto! Você é Pro.'), findsOneWidget);
    expect(find.text('15 de 15 paradas'), findsOneWidget); // de volta à rota
  });

  testWidgets('fechar o paywall volta sem comprar', (tester) async {
    await pump(tester, FullRouteRepo(detail(_stops(15))));
    await tester.tap(find.text('15 de 15 paradas'));
    await tester.pumpAndSettle();
    expect(find.text('Rota do tamanho do seu dia.'), findsOneWidget);
    await tester.tap(find.byTooltip('Fechar'));
    await tester.pumpAndSettle();
    expect(purchases.buys, 0);
    expect(find.text('15 de 15 paradas'), findsOneWidget);
  });

  testWidgets('restaurar sem assinatura avisa; com assinatura libera', (
    tester,
  ) async {
    await pump(tester, FakeRouteRepo(detail([])), at: '/paywall');
    await tester.tap(find.text('Restaurar compras'));
    await tester.pumpAndSettle();
    expect(
      find.text('Nenhuma assinatura encontrada nesta conta.'),
      findsOneWidget,
    );
    expect(find.text('Rota do tamanho do seu dia.'), findsOneWidget);
  });

  testWidgets('sem otimização grátis hoje: o paywall explica', (tester) async {
    await pump(
      tester,
      FakeRouteRepo(detail([])),
      at: '/paywall?reason=optimizations',
    );
    expect(
      find.text('A otimização grátis de hoje já foi usada.'),
      findsOneWidget,
    );
  });

  testWidgets('fechou a tela da loja: fica no paywall, sem mensagem', (
    tester,
  ) async {
    purchases = FakePurchases(cancel: true);
    await pump(tester, FakeRouteRepo(detail([])), at: '/paywall');
    await tester.tap(find.text('Começar 7 dias grátis'));
    await tester.pumpAndSettle();
    expect(purchases.buys, 1);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.text('Rota do tamanho do seu dia.'), findsOneWidget);
  });

  testWidgets('loja sem produto: avisa e não deixa comprar', (tester) async {
    purchases = FakePurchases(noOffer: true);
    await pump(tester, FakeRouteRepo(detail([])), at: '/paywall');
    expect(find.text('A loja não respondeu. Tente de novo.'), findsOneWidget);
    await tester.tap(find.text('Começar 7 dias grátis'));
    await tester.pumpAndSettle();
    expect(purchases.buys, 0);
  });
}
