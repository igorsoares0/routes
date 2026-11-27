import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:routesmobile/core/db/database.dart';
import 'package:routesmobile/features/run/data/run_repository.dart';
import 'package:routesmobile/features/run/data/sync_service.dart';

import 'fake_run.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late FakeSyncApi server;
  late SyncService sync;
  late RunRepository run;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    server = FakeSyncApi(optimizedRoute());
    sync = SyncService(db, server);
    var ids = 0;
    run = RunRepository(db, server, sync, newId: () => 'c${ids++}');
    await run.download('r1');
    await sync.syncNow();
  });

  tearDown(() => db.close());

  Future<int> queued() => run.pendingCount().first;

  test(
    'sem sinal: a tela mostra na hora e a fila guarda; com sinal, tudo sobe',
    () async {
      server.online = false;
      await run.start('r1');
      await run.complete('r1', 'a', status: 'delivered');
      await run.complete('r1', 'b', status: 'failed', failureReason: 'absent');
      await sync.syncNow();

      final local = (await run.local('r1'))!;
      expect(local.status, 'in_progress');
      expect(local.stops.map((s) => s.status), [
        'delivered',
        'failed',
        'pending',
      ]);
      expect(await queued(), 3);
      expect(server.routes['r1']!.status, 'optimized'); // nada chegou

      server.online = true;
      expect(await sync.syncNow(), isTrue);
      expect(await queued(), 0);
      expect(server.applied, ['c0', 'c1', 'c2']); // na ordem em que aconteceram
      expect(server.routes['r1']!.stops.map((s) => s.status), [
        'delivered',
        'failed',
        'pending',
      ]);
      expect((await run.local('r1'))!.stops[1].failureReason, 'absent');
    },
  );

  test('caiu depois de enviar: reenvia o mesmo lote e nada se perde', () async {
    server.failFetch = true;
    await run.complete('r1', 'a', status: 'delivered');
    await sync.syncNow();
    expect(await queued(), 1); // enviado, mas não confirmado no celular
    expect((await run.local('r1'))!.stops.first.status, 'delivered');

    server.failFetch = false;
    await sync.syncNow();
    expect(await queued(), 0);
    // Reenviado com o mesmo id (uma vez ou mais): o servidor aceita sem efeito novo
    expect(server.applied.length, greaterThanOrEqualTo(2));
    expect(server.applied.toSet(), {'c0'});
    expect(server.routes['r1']!.stops.first.status, 'delivered');
  });

  test('foto: espera o sinal e vai junto com a conclusão, na ordem', () async {
    server.online = false;
    await run.complete(
      'r1',
      'a',
      status: 'delivered',
      photoPath: '/tmp/a.webp',
    );
    await run.complete('r1', 'b', status: 'delivered');
    expect((await run.local('r1'))!.stops.first.hasPhoto, isTrue);
    await sync.syncNow();
    expect(server.syncCalls, isEmpty);

    server.online = true;
    await sync.syncNow();
    expect(server.uploads, ['/tmp/a.webp']);
    final sent = server.syncCalls.single;
    expect(sent.map((c) => c['stop_id']), ['a', 'b']);
    expect((sent.first['data'] as Map)['photo_key'], 'proofs/u/r1/a.webp');
    expect(server.routes['r1']!.stops.first.hasPhoto, isTrue);
  });

  test('a tela acompanha cada ação pelo banco local', () async {
    final seen = <String>[];
    final sub = run.watch('r1').listen((r) => seen.add(r!.status));
    await pumpEventQueue();
    await run.start('r1');
    await sync.syncNow();
    await pumpEventQueue();
    await sub.cancel();
    expect(seen.first, 'optimized');
    expect(seen.last, 'in_progress');
  });

  test('ação durante um envio também sobe', () async {
    await run.start('r1');
    final first = sync.syncNow();
    await run.complete('r1', 'a', status: 'delivered');
    await first;
    await sync.syncNow();
    expect(await queued(), 0);
    expect(server.routes['r1']!.stops.first.status, 'delivered');
  });

  test('rota excluída em outro lugar some do celular', () async {
    await run.start('r1');
    server.routes.remove('r1');
    server.routes['other'] = optimizedRoute(id: 'other');
    await sync.syncNow();
    expect(await run.local('r1'), isNull);
    expect(await queued(), 0);
  });

  test('sem sinal ao iniciar: usa a rota já guardada', () async {
    server.online = false;
    final r = await run.download('r1');
    expect(r!.id, 'r1');
    expect(await run.running(), isEmpty);
    await run.start('r1');
    expect((await run.running()).single.id, 'r1');
  });
}
