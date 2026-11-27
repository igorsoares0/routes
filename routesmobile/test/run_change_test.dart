import 'package:flutter_test/flutter_test.dart';
import 'package:routesmobile/features/run/domain/run_change.dart';

import 'fake_run.dart';

void main() {
  var n = 0;
  final t0 = DateTime(2026, 11, 25, 9);
  RunChange change(String type, {String? stop, Map<String, dynamic>? data}) =>
      RunChange(
        id: 'c${n++}',
        type: type,
        routeId: 'r1',
        stopId: stop,
        data: data ?? const {},
        at: t0.add(Duration(minutes: n)),
      );
  RunChange done(String stop, String status, {String? reason}) => change(
    RunChange.complete,
    stop: stop,
    data: {'status': status, 'failure_reason': ?reason},
  );

  test('iniciar, concluir paradas e encerrar sozinha na última', () {
    var r = applyChanges(optimizedRoute(), [change(RunChange.start)]);
    expect(r.status, 'in_progress');
    expect(r.startedAt, isNotNull);
    expect(r.nextStop!.id, 'a');

    r = applyChanges(r, [done('a', 'delivered')]);
    expect(r.currentLeg, 1);
    expect(r.nextStop!.id, 'b');
    expect(r.stops.first.completedAt, isNotNull);

    r = applyChanges(r, [done('b', 'failed', reason: 'absent')]);
    expect(r.stops[1].failureReason, 'absent');

    r = applyChanges(r, [done('c', 'skipped')]);
    expect(r.status, 'done');
    expect(r.finishedAt, isNotNull);
    expect(r.nextStop, isNull);

    // Desfazer depois do fim reabre
    r = applyChanges(r, [done('c', 'pending')]);
    expect(r.status, 'in_progress');
    expect(r.finishedAt, isNull);
    expect(r.nextStop!.id, 'c');
    expect(r.currentLeg, 2);
  });

  test('concluir a primeira parada inicia a rota', () {
    final r = applyChanges(optimizedRoute(), [done('a', 'delivered')]);
    expect(r.status, 'in_progress');
    expect(r.startedAt, isNotNull);
  });

  test('encerrar antes do fim mantém as pendentes', () {
    final r = applyChanges(optimizedRoute(), [
      change(RunChange.start),
      done('a', 'delivered'),
      change(RunChange.finish),
    ]);
    expect(r.status, 'done');
    expect(r.stops.map((s) => s.status), ['delivered', 'pending', 'pending']);
  });

  test('desfazer apaga motivo e horário', () {
    final r = applyChanges(optimizedRoute(), [
      done('a', 'failed', reason: 'refused'),
      done('a', 'pending'),
    ]);
    final a = r.stops.first;
    expect(a.status, 'pending');
    expect(a.failureReason, isNull);
    expect(a.completedAt, isNull);
  });

  test('horário local com fuso, como a API', () {
    expect(
      isoLocal(DateTime(2026, 11, 25, 9, 2)),
      matches(RegExp(r'^2026-11-25T09:02:00[+-]\d\d:\d\d$')),
    );
  });
}
