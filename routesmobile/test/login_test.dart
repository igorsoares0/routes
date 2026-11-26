import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:routesmobile/core/api/api_client.dart';
import 'package:routesmobile/core/auth/auth_service.dart';
import 'package:routesmobile/core/prefs.dart';

import 'fake_auth.dart';
import 'fake_location.dart';
import 'first_run_test.dart' show start;

void main() {
  setUpAll(() => initializeDateFormatting());

  testWidgets('sem login abre a entrada; Google entra e segue', (tester) async {
    final auth = FakeAuth();
    await tester.pumpWidget(
      await start({permissionIntroShownKey: true}, FakeLocation(), auth: auth),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sua rota do dia, na ordem certa.'), findsOneWidget);
    expect(
      find.text('Continuar com Apple'),
      findsNothing,
    ); // Apple só no iPhone
    await tester.tap(find.text('Continuar com Google'));
    await tester.pumpAndSettle();
    expect(auth.calls, ['google']);
    expect(find.text('Sua rota do dia, na ordem certa.'), findsNothing);
    expect(find.text('CA'), findsOneWidget); // iniciais em "Minhas rotas"
  });

  testWidgets('e-mail: erro traduzido, depois cria conta', (tester) async {
    final auth = FakeAuth()..failWith = AuthError('invalid_credentials');
    await tester.pumpWidget(
      await start({permissionIntroShownKey: true}, FakeLocation(), auth: auth),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entrar com e-mail'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'ana@exemplo.com');
    await tester.enterText(find.byType(TextField).last, 'segredo1');
    await tester.pump();
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(find.text('E-mail ou senha incorretos.'), findsOneWidget);

    auth.failWith = null;
    await tester.tap(find.text('Não tem conta? Criar conta'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Criar conta'));
    await tester.pumpAndSettle();
    expect(auth.calls.last, 'create:ana@exemplo.com');
    expect(find.text('A'), findsOneWidget); // iniciais pelo e-mail
  });

  testWidgets('sair volta para a entrada', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    final auth = FakeAuth(user: FakeAuth.driver);
    await tester.pumpWidget(
      await start({permissionIntroShownKey: true}, FakeLocation(), auth: auth),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('CA'));
    await tester.pumpAndSettle();
    expect(find.text('carlos@exemplo.com'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Sair'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();
    expect(auth.calls.last, 'signout');
    expect(find.text('Sua rota do dia, na ordem certa.'), findsOneWidget);
  });

  test('API: manda o token e, em 401, renova e repete uma vez', () async {
    final auth = FakeAuth(user: FakeAuth.driver);
    final adapter = _Adapter();
    final dio = Dio(BaseOptions(baseUrl: 'http://api'))
      ..httpClientAdapter = adapter;
    final api = ApiClient(dio: dio, token: auth.idToken, locale: () => 'pt-BR');
    final data = await api.get<Map<String, dynamic>>('/v1/me');
    expect(data['ok'], true);
    expect(adapter.auths, ['Bearer token-0', 'Bearer token-1']);
    expect(adapter.langs.first, 'pt-BR');
    expect(auth.tokenRefreshes, 1);
  });
}

/// Servidor falso: recusa o primeiro token (expirado) e aceita o renovado.
class _Adapter implements HttpClientAdapter {
  final auths = <String>[];
  final langs = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<List<int>>? body,
    Future<void>? cancel,
  ) async {
    auths.add(o.headers['Authorization'] as String);
    langs.add(o.headers['Accept-Language'] as String);
    final ok = o.headers['Authorization'] == 'Bearer token-1';
    return ResponseBody.fromString(
      ok ? '{"ok": true}' : '{"error": {"code": "invalid_token"}}',
      ok ? 200 : 401,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
