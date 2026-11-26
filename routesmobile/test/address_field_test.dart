import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:routesmobile/core/api/api_client.dart';
import 'package:routesmobile/core/theme/rotas_theme.dart';
import 'package:routesmobile/features/address/data/suggest_repository.dart';
import 'package:routesmobile/features/address/presentation/address_field.dart';
import 'package:routesmobile/features/routes/domain/route_detail.dart';
import 'package:routesmobile/l10n/app_localizations.dart';

const street = AddressSuggestion(
  label: 'Rua das Flores',
  district: 'Centro',
  city: 'Testopolis',
  location: LonLat(lon: -51.15, lat: -29.77),
  kind: 'street',
  source: 'cnefe',
  text: 'Rua das Flores, ',
);
const house = AddressSuggestion(
  label: 'Rua das Flores, 100',
  district: 'Centro',
  city: 'Testopolis',
  location: LonLat(lon: -51.15, lat: -29.77),
  kind: 'address',
  numberStatus: 'exact',
  source: 'cnefe',
  text: 'Rua das Flores, 100, Centro, Testopolis',
);

class FakeSuggest extends SuggestRepository {
  FakeSuggest() : super(ApiClient());
  final queries = <String>[];

  @override
  Future<List<AddressSuggestion>> suggest(String q, {LonLat? near}) async {
    queries.add(q);
    return RegExp(r'\d').hasMatch(q) ? [house] : [street];
  }
}

Widget app(FakeSuggest repo, {required List<Object> out}) => ProviderScope(
  overrides: [suggestRepositoryProvider.overrideWithValue(repo)],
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
    home: Scaffold(
      body: AddressField(onPicked: out.add, onSubmitted: out.add),
    ),
  ),
);

void main() {
  testWidgets('espera parar de digitar; rua e depois número', (tester) async {
    final repo = FakeSuggest();
    final out = <Object>[];
    await tester.pumpWidget(app(repo, out: out));

    await tester.enterText(find.byType(TextField), 'f');
    await tester.enterText(find.byType(TextField), 'fl');
    await tester.enterText(find.byType(TextField), 'flo');
    await tester.pump(const Duration(milliseconds: 200));
    expect(repo.queries, isEmpty); // ainda digitando
    await tester.pump(const Duration(milliseconds: 300));
    expect(repo.queries, ['flo']); // uma consulta só, depois da pausa
    await tester.pump();
    expect(find.text('Rua das Flores'), findsOneWidget);
    expect(find.textContaining('escolha e digite o número'), findsOneWidget);

    // Rua escolhida: preenche o campo e espera o número
    await tester.tap(find.text('Rua das Flores'));
    await tester.pump();
    expect(find.text('Rua das Flores, '), findsOneWidget);
    expect(out, isEmpty);

    await tester.enterText(find.byType(TextField), 'Rua das Flores, 100');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.textContaining('número confirmado'), findsOneWidget);
    await tester.tap(find.widgetWithText(InkWell, 'Rua das Flores, 100'));
    await tester.pump();
    expect(out.single, house); // entra já localizada
  });

  testWidgets('sem escolher: Enter manda o texto digitado', (tester) async {
    final out = <Object>[];
    await tester.pumpWidget(app(FakeSuggest(), out: out));
    await tester.enterText(find.byType(TextField), 'Av. Brasil 50');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump(const Duration(milliseconds: 500));
    expect(out, ['Av. Brasil 50']);
  });
}
