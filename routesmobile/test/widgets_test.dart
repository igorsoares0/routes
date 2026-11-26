import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:routesmobile/core/theme/rotas_theme.dart';
import 'package:routesmobile/core/widgets/buttons.dart';
import 'package:routesmobile/core/widgets/callout.dart';
import 'package:routesmobile/core/widgets/info_chip.dart';
import 'package:routesmobile/core/widgets/next_stop_card.dart';
import 'package:routesmobile/core/widgets/rotas_bottom_sheet.dart';
import 'package:routesmobile/core/widgets/stop_badge.dart';
import 'package:routesmobile/core/widgets/stop_list_tile.dart';

Widget wrap(Widget child, {Brightness b = Brightness.light}) => MaterialApp(
  theme: buildRotasTheme(b),
  home: Scaffold(
    body: SingleChildScrollView(
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  ),
);

void main() {
  for (final b in Brightness.values) {
    group('tema ${b.name}', () {
      testWidgets('PrimaryButton: 62 dp, toque e carregando', (tester) async {
        var taps = 0;
        await tester.pumpWidget(
          wrap(
            PrimaryButton(label: 'Otimizar', onPressed: () => taps++),
            b: b,
          ),
        );
        expect(tester.getSize(find.byType(FilledButton)).height, 62);
        await tester.tap(find.text('Otimizar'));
        expect(taps, 1);

        await tester.pumpWidget(
          wrap(
            PrimaryButton(
              label: 'Otimizar',
              loading: true,
              loadingLabel: 'Otimizando…',
              onPressed: () => taps++,
            ),
            b: b,
          ),
        );
        expect(find.text('Otimizando…'), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.tap(find.byType(FilledButton));
        expect(taps, 1, reason: 'carregando não aceita toque');
      });

      testWidgets('SecondaryButton: no mínimo 48 dp', (tester) async {
        await tester.pumpWidget(
          wrap(
            Column(
              children: [
                SecondaryButton(label: 'A', onPressed: () {}, height: 40),
                SecondaryButton(
                  label: 'B',
                  onPressed: () {},
                  variant: SecondaryVariant.ink,
                  height: 58,
                ),
              ],
            ),
            b: b,
          ),
        );
        expect(tester.getSize(find.byType(OutlinedButton)).height, 48);
        expect(tester.getSize(find.byType(FilledButton)).height, 58);
      });

      testWidgets('StopBadge: tamanhos de lista e de cartão', (tester) async {
        await tester.pumpWidget(
          wrap(
            const Row(
              children: [
                StopBadge(number: 3),
                StopBadge(number: 14, size: StopBadgeSize.card),
              ],
            ),
            b: b,
          ),
        );
        expect(
          tester.getSize(find.byType(StopBadge).first),
          const Size(30, 30),
        );
        expect(tester.getSize(find.byType(StopBadge).last), const Size(52, 52));
        expect(find.text('14'), findsOneWidget);
      });

      testWidgets('InfoChip: 34 dp normal, 20 dp compacto', (tester) async {
        await tester.pumpWidget(
          wrap(
            const Row(
              children: [
                InfoChip(label: 'AP 302'),
                InfoChip(label: '2 pacotes', compact: true),
              ],
            ),
            b: b,
          ),
        );
        expect(tester.getSize(find.byType(InfoChip).first).height, 34);
        expect(tester.getSize(find.byType(InfoChip).last).height, 20);
      });

      testWidgets('Callout: tocável com no mínimo 48 dp', (tester) async {
        var taps = 0;
        await tester.pumpWidget(
          wrap(
            Callout(
              count: 2,
              title: 'Para conferir.',
              message: 'O pino pode estar fora da porta.',
              actionLabel: 'Revisar',
              onTap: () => taps++,
            ),
            b: b,
          ),
        );
        expect(
          tester.getSize(find.byType(Callout)).height,
          greaterThanOrEqualTo(48),
        );
        await tester.tap(find.text('Revisar'));
        expect(taps, 1);
      });

      testWidgets('StopListTile: remover com área de toque ≥ 44 dp e rótulo', (
        tester,
      ) async {
        var removed = 0;
        await tester.pumpWidget(
          wrap(
            StopListTile(
              title: 'R. Vergueiro, 1421',
              subtitle: 'Paraíso',
              onRemove: () => removed++,
              removeTooltip: 'Remover',
            ),
            b: b,
          ),
        );
        final button = find.byType(IconButton);
        final size = tester.getSize(button);
        expect(size.width, greaterThanOrEqualTo(44));
        expect(size.height, greaterThanOrEqualTo(44));
        expect(find.byTooltip('Remover'), findsOneWidget);
        await tester.tap(button);
        expect(removed, 1);
        expect(
          tester.getSize(find.byType(StopListTile)).height,
          greaterThanOrEqualTo(56),
        );
      });

      testWidgets('StopListTile otimizada: número e horário', (tester) async {
        await tester.pumpWidget(
          wrap(
            const StopListTile(
              title: 'Av. Paulista, 1578',
              variant: StopTileVariant.optimized,
              sequence: 2,
              eta: '13:58',
            ),
            b: b,
          ),
        );
        expect(find.text('2'), findsOneWidget);
        expect(find.text('13:58'), findsOneWidget);
      });

      testWidgets('NextStopCard e RotasBottomSheet montam', (tester) async {
        await tester.pumpWidget(
          wrap(
            const Column(
              children: [
                NextStopCard(
                  sequence: 14,
                  caption: 'Próxima parada',
                  distanceLine: '1,4 km · 6 min',
                  eta: '14:22',
                  etaCaption: 'previsto',
                  address: 'R. Joaquim Floriano, 466',
                  note: 'Interfone 52',
                ),
                RotasBottomSheet(child: Text('conteúdo')),
              ],
            ),
            b: b,
          ),
        );
        expect(find.text('R. Joaquim Floriano, 466'), findsOneWidget);
        expect(find.text('Interfone 52'), findsOneWidget);
        expect(find.text('conteúdo'), findsOneWidget);
      });
    });
  }
}
