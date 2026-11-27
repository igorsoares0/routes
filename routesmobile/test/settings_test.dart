import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:routesmobile/features/settings/domain/me.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:routesmobile/core/prefs.dart';
import 'package:routesmobile/features/routes/domain/route_summary.dart';

import 'fake_auth.dart';
import 'fake_location.dart';
import 'fake_me.dart';
import 'first_run_test.dart' show start;

final optimized = RouteSummary(
  id: 'r1',
  name: 'Segunda',
  status: 'optimized',
  stopCount: 12,
  totalDistanceM: 41200,
  createdAt: DateTime(2026, 11, 24),
);

Future<void> openSettings(
  WidgetTester tester,
  FakeMe me, {
  FakeAuth? auth,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.6;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    await start(
      {permissionIntroShownKey: true},
      FakeLocation(),
      auth: auth,
      me: me,
      routes: [optimized],
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('CA'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => initializeDateFormatting());

  testWidgets('mostra a conta e as preferências', (tester) async {
    await openSettings(tester, FakeMe());
    expect(find.text('Ajustes'), findsOneWidget);
    expect(find.text('Carlos Alberto'), findsOneWidget);
    expect(find.text('carlos@exemplo.com'), findsOneWidget);
    expect(find.text('Automático'), findsOneWidget); // app de navegação
    expect(find.text('2 min'), findsOneWidget); // tempo em cada parada
    expect(find.text('Quilômetros'), findsOneWidget);
    expect(find.text('Plano grátis'), findsOneWidget);
    expect(find.text('Ver o Pro'), findsOneWidget);
  });

  testWidgets('Pro em teste: mostra até quando e avisa ao excluir a conta', (
    tester,
  ) async {
    final me = FakeMe();
    me.me = me.me.copyWith(
      plan: const Plan(
        pro: true,
        proUntil: '2026-12-04T12:00:00+00:00',
        proStatus: 'in_trial',
        maxStops: 250,
        optimizationsPerDay: 100,
      ),
    );
    await openSettings(tester, me);
    expect(find.text('Teste grátis até 04/12'), findsOneWidget);
    expect(find.text('Pro'), findsOneWidget); // selo no topo
    await tester.ensureVisible(find.text('Excluir conta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir conta'));
    await tester.pumpAndSettle();
    expect(find.textContaining('cancele no Google Play'), findsOneWidget);
  });

  testWidgets('milhas: salva e a lista de rotas passa a mostrar mi', (
    tester,
  ) async {
    final me = FakeMe();
    await openSettings(tester, me);
    await tester.tap(find.text('Distância'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Milhas'));
    await tester.pumpAndSettle();
    expect(me.patches.last, {
      'prefs': {'units': 'mi'},
    });
    expect(find.text('Milhas'), findsOneWidget);
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.text('12 paradas · 25,6 mi'), findsOneWidget);
  });

  testWidgets('tempo em cada parada', (tester) async {
    final me = FakeMe();
    await openSettings(tester, me);
    await tester.tap(find.text('Tempo em cada parada'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5 min'));
    await tester.pumpAndSettle();
    expect(me.patches.last, {
      'prefs': {'service_time_s': 300},
    });
  });

  testWidgets('comprovante na entrega: liga por padrão e desliga', (
    tester,
  ) async {
    final me = FakeMe();
    await openSettings(tester, me);
    final toggle = find.byType(Switch);
    await tester.ensureVisible(toggle);
    expect(tester.widget<Switch>(toggle).value, isTrue);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(me.patches.last, {
      'prefs': {'proof_on_delivery': false},
    });
    expect(tester.widget<Switch>(toggle).value, isFalse);
  });

  testWidgets('excluir conta pede confirmação, apaga e sai', (tester) async {
    final me = FakeMe();
    final auth = FakeAuth(user: FakeAuth.driver);
    await openSettings(tester, me, auth: auth);
    await tester.ensureVisible(find.text('Excluir conta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir conta'));
    await tester.pumpAndSettle();
    expect(find.text('Excluir sua conta?'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(me.deleted, false);

    await tester.ensureVisible(find.text('Excluir conta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir conta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir para sempre'));
    await tester.pumpAndSettle();
    expect(me.deleted, true);
    expect(auth.calls.last, 'signout');
    expect(find.text('Sua rota do dia, na ordem certa.'), findsOneWidget);
  });
}
