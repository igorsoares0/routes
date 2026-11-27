import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:routesmobile/core/map/route_map_view.dart';
import 'package:routesmobile/core/nav/navigation.dart';
import 'package:routesmobile/core/theme/rotas_theme.dart';
import 'package:routesmobile/features/routes/domain/route_detail.dart';
import 'package:routesmobile/features/run/data/photo_service.dart';
import 'package:routesmobile/features/run/data/run_repository.dart';
import 'package:routesmobile/features/run/presentation/proof_screen.dart';
import 'package:routesmobile/features/run/presentation/run_controller.dart';
import 'package:routesmobile/features/run/presentation/run_screen.dart';
import 'package:routesmobile/features/settings/presentation/me_controller.dart';
import 'package:routesmobile/l10n/app_localizations.dart';

import 'fake_run.dart';

class FakeNavigation extends Navigation {
  final opened = <(NavApp, LonLat)>[];

  @override
  Future<NavApp> resolve(NavApp? chosen) async => chosen ?? NavApp.waze;

  @override
  Future<bool> open(NavApp app, LonLat p) async {
    opened.add((app, p));
    return true;
  }
}

Widget fakeRunMap({
  Key? key,
  required RouteDetail route,
  required double bottomInset,
  Stop? focus,
  bool run = false,
}) => Container(color: Colors.grey, child: Text('foco: ${focus?.id ?? '-'}'));

RouteDetail withEtas(RouteDetail r) => r.copyWith(
  stops: [
    for (final (i, s) in r.stops.indexed)
      s.copyWith(
        eta: '2026-11-25T${(8 + i).toString().padLeft(2, '0')}:15:00-03:00',
        notes: i == 0 ? 'Interfone 52' : null,
        complements: i == 0 ? ['Apto 52'] : const [],
        packageCount: i == 0 ? 3 : 1,
      ),
  ],
);

void main() {
  late FakeRunRepository run;
  late FakeNavigation nav;
  late StreamController<LonLat> gps;
  late FakePhotos photos;

  setUp(() {
    run = FakeRunRepository(withEtas(optimizedRoute()));
    nav = FakeNavigation();
    gps = StreamController<LonLat>.broadcast();
    photos = FakePhotos();
  });

  Future<void> pumpRun(
    WidgetTester tester, {
    bool started = true,
    bool proof = false, // Ajustes → "Comprovante na entrega"
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    await run.download('r1');
    if (started) await run.start('r1');
    final router = GoRouter(
      initialLocation: '/routes/r1/run',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('minhas rotas')),
        GoRoute(
          path: '/routes/:id/run',
          builder: (_, _) => const RunScreen(routeId: 'r1'),
          routes: [
            GoRoute(
              path: 'proof/:stopId',
              builder: (_, state) => ProofScreen(
                routeId: 'r1',
                stopId: state.pathParameters['stopId']!,
                failed: state.uri.queryParameters['failed'] == '1',
              ),
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          runRepositoryProvider.overrideWithValue(run),
          routeMapBuilderProvider.overrideWithValue(fakeRunMap),
          navigationProvider.overrideWithValue(nav),
          unitsProvider.overrideWithValue('km'),
          runPositionProvider.overrideWith((ref) => gps.stream),
          proofOnDeliveryProvider.overrideWithValue(proof),
          photoServiceProvider.overrideWithValue(photos),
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

  testWidgets('mostra a próxima parada com o que importa na porta', (
    tester,
  ) async {
    await pumpRun(tester);
    expect(find.text('0 de 3'), findsOneWidget);
    expect(find.text('fim 10:15'), findsOneWidget);
    expect(find.text('Rua a, 10'), findsOneWidget);
    expect(find.text('08:15'), findsOneWidget);
    expect(find.text('Apto 52'), findsOneWidget);
    expect(find.text('3 pacotes'), findsOneWidget);
    expect(find.text('Interfone 52'), findsOneWidget);
    expect(
      find.textContaining('1,0 km · 2 min', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('foco: a'), findsOneWidget);
    expect(find.text('no Waze'), findsOneWidget);
  });

  testWidgets('entregue passa para a próxima; desfazer volta', (tester) async {
    await pumpRun(tester);
    await tester.tap(find.text('Entregue'));
    await tester.pumpAndSettle();
    expect(find.text('Rua b, 20'), findsOneWidget);
    expect(find.text('1 de 3'), findsOneWidget);
    expect(find.text('Parada 1 entregue'), findsOneWidget);

    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();
    expect(find.text('Rua a, 10'), findsOneWidget);
    expect(run.current!.stops.first.status, 'pending');
  });

  testWidgets('não entregue abre o comprovante com o motivo', (tester) async {
    await pumpRun(tester);
    await tester.tap(find.text('Não entregue'));
    await tester.pumpAndSettle();
    expect(find.text('O que aconteceu?'), findsOneWidget);
    await tester.tap(find.text('Recusado'));
    await tester.enterText(find.byType(TextField), 'Cliente recusou');
    await tester.tap(find.text('Registrar e ir para a 2'));
    await tester.pumpAndSettle();
    final a = run.current!.stops.first;
    expect(a.status, 'failed');
    expect(a.failureReason, 'refused');
    expect(a.proofNote, 'Cliente recusou');
    expect(a.notes, 'Interfone 52'); // recado do cliente continua
    expect(find.text('Rua b, 20'), findsOneWidget);
    expect(find.text('Parada 1: não entregue'), findsOneWidget);
  });

  testWidgets('entregue com comprovante: foto e observação', (tester) async {
    await pumpRun(tester, proof: true);
    await tester.tap(find.text('Entregue'));
    await tester.pumpAndSettle();
    expect(find.text('Tirar foto'), findsOneWidget);
    expect(find.text('Apto 52 · 3 pacotes'), findsOneWidget);
    await tester.tap(find.text('Tirar foto'));
    await tester.pumpAndSettle();
    expect(find.text('Trocar foto'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Com o porteiro');
    await tester.tap(find.text('Confirmar e ir para a 2'));
    await tester.pumpAndSettle();
    final a = run.current!.stops.first;
    expect(a.status, 'delivered');
    expect(a.hasPhoto, isTrue);
    expect(a.proofNote, 'Com o porteiro');
    expect(run.changes.last.photoPath, 'C:/fotos/foto0.webp');
    expect(photos.discarded, isEmpty);
    expect(find.text('Parada 1 entregue'), findsOneWidget);
  });

  testWidgets('trocar a foto descarta a anterior; fechar descarta tudo', (
    tester,
  ) async {
    await pumpRun(tester, proof: true);
    await tester.tap(find.text('Entregue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tirar foto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trocar foto'));
    await tester.pumpAndSettle();
    expect(photos.discarded, ['C:/fotos/foto0.webp']);
    await tester.tap(find.byTooltip('Fechar'));
    await tester.pumpAndSettle();
    expect(photos.discarded, ['C:/fotos/foto0.webp', 'C:/fotos/foto1.webp']);
    expect(run.current!.stops.first.status, 'pending');
    expect(find.text('Rua a, 10'), findsOneWidget);
  });

  testWidgets('última parada: confirmar e concluir', (tester) async {
    await pumpRun(tester, proof: true);
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('Pular'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Entregue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar e concluir'));
    await tester.pumpAndSettle();
    expect(find.text('Dia fechado.'), findsOneWidget);
  });

  testWidgets('navegar abre o app escolhido no destino', (tester) async {
    await pumpRun(tester);
    await tester.tap(find.text('Navegar'));
    await tester.pumpAndSettle();
    expect(nav.opened.single.$1, NavApp.waze);
    expect(nav.opened.single.$2, run.current!.stops.first.location);
  });

  testWidgets('perto da parada: sugere marcar entregue (RF-47)', (
    tester,
  ) async {
    await pumpRun(tester);
    expect(find.textContaining('Chegou?'), findsNothing);
    final a = run.current!.stops.first.location!;
    gps.add(LonLat(lon: a.lon + 0.0003, lat: a.lat)); // ~30 m
    await tester.pumpAndSettle();
    expect(find.text('Chegou? Está a 29 m.'), findsOneWidget);
    await tester.tap(find.text('Marcar entregue'));
    await tester.pumpAndSettle();
    expect(run.current!.stops.first.status, 'delivered');
  });

  testWidgets('sem sinal: mostra quantas ações esperam', (tester) async {
    run.pending = 2;
    await pumpRun(tester);
    expect(find.byIcon(Icons.cloud_off_outlined), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('pular as três encerra a rota', (tester) async {
    await pumpRun(tester);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Pular'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Dia fechado.'), findsOneWidget);
    // Resumo: 0 de 3 entregues; as três aparecem como puladas
    expect(find.text('0'), findsOneWidget);
    expect(find.text('Pulada · 09:02'), findsOneWidget);
    await tester.tap(find.text('Voltar às rotas'));
    await tester.pumpAndSettle();
    expect(find.text('minhas rotas'), findsOneWidget);
  });

  testWidgets('resumo do dia: entregas, falhas, distância e economia', (
    tester,
  ) async {
    await pumpRun(tester);
    await tester.tap(find.text('Entregue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Não entregue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Registrar e ir para a 3'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entregue'));
    await tester.pumpAndSettle();

    expect(find.text('Dia fechado.'), findsOneWidget);
    expect(find.text('QUARTA · 25 NOV'), findsOneWidget);
    expect(find.text('2'), findsNWidgets(2)); // entregues e o selo da parada 2
    expect(find.text('de 3 paradas\nentregues'), findsOneWidget);
    expect(find.text('4,0 km'), findsOneWidget); // distância da rota
    expect(find.text('3 min'), findsOneWidget); // 09:01 → 09:04
    expect(find.text('−1,0 km'), findsOneWidget); // economia
    expect(find.text('Rua b, 20'), findsOneWidget); // única não entregue
    expect(find.text('Ninguém atendeu · 09:03'), findsOneWidget);
    expect(find.text('Duplicar para amanhã'), findsOneWidget);
  });

  testWidgets('encerrar o dia antes do fim pergunta antes', (tester) async {
    await pumpRun(tester);
    await tester.tap(find.text('Encerrar dia'));
    await tester.pumpAndSettle();
    expect(
      find.text('3 paradas ainda estão pendentes e ficam assim.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Encerrar'));
    await tester.pumpAndSettle();
    expect(run.current!.status, 'done');
    expect(find.text('Dia fechado.'), findsOneWidget);
  });

  testWidgets('lista de paradas permite desfazer', (tester) async {
    await pumpRun(tester);
    await tester.tap(find.text('Entregue'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.format_list_bulleted));
    await tester.pumpAndSettle();
    expect(find.text('Paradas'), findsOneWidget);
    await tester.tap(
      find.text('Desfazer').last,
    ); // o da lista (o outro é o aviso)
    await tester.pumpAndSettle();
    expect(run.current!.stops.first.status, 'pending');
  });

  testWidgets('rota que não está no celular: pede conexão', (tester) async {
    run.server = withEtas(optimizedRoute());
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    final empty = _NeverSaved(run.server);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          runRepositoryProvider.overrideWithValue(empty),
          routeMapBuilderProvider.overrideWithValue(fakeRunMap),
          unitsProvider.overrideWithValue('km'),
          runPositionProvider.overrideWith((ref) => gps.stream),
        ],
        child: MaterialApp(
          theme: buildRotasTheme(Brightness.light),
          locale: const Locale('pt'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const RunScreen(routeId: 'r1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('não está guardada no celular'), findsOneWidget);
  });
}

/// Sem sinal e sem cópia: download não traz nada.
class _NeverSaved extends FakeRunRepository {
  _NeverSaved(super.server);

  @override
  Future<RouteDetail?> download(String routeId) async => null;
}
