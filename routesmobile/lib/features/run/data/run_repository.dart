import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/db/database.dart';
import '../../routes/domain/route_detail.dart';
import '../domain/run_change.dart';
import 'sync_api.dart';
import 'sync_service.dart';

/// Execução da rota com ou sem sinal (RF-40 a RF-45, doc §18 "Offline e sincronização").
///
/// - Ao iniciar, a rota é baixada para o banco local.
/// - Cada ação grava na fila na hora e nunca espera a rede; o [SyncService] envia depois.
/// - A tela observa [watch]: versão do servidor + fila aplicada por cima.
class RunRepository {
  RunRepository(
    this._db,
    this._api,
    this._sync, {
    DateTime Function()? clock,
    String Function()? newId,
  }) : _clock = clock ?? DateTime.now,
       _newId = newId ?? const Uuid().v4;

  final AppDatabase _db;
  final SyncApi _api;
  final SyncService _sync;
  final DateTime Function() _clock;
  final String Function() _newId;

  /// Baixa a rota do servidor e guarda no celular. Sem sinal, usa a que já estava guardada.
  Future<RouteDetail?> download(String routeId) async {
    try {
      await save(_db, await _api.fetchRoute(routeId));
    } catch (_) {
      // sem sinal: segue com a versão guardada (se houver)
    }
    return local(routeId);
  }

  Future<RouteDetail?> local(String routeId) async {
    final row = await (_db.select(
      _db.runRoutes,
    )..where((t) => t.id.equals(routeId))).getSingleOrNull();
    if (row == null) return null;
    return applyChanges(
      _decode(row.json),
      await pending(_db, routeId: routeId),
    );
  }

  /// A rota como o motorista a vê agora; atualiza a cada ação e a cada sincronização.
  Stream<RouteDetail?> watch(String routeId) => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {
          _db.runRoutes,
          _db.outboxItems,
        }, // emite a cada mudança nas duas
      )
      .watch()
      .asyncMap((_) => local(routeId));

  /// Rotas guardadas no celular que ainda estão em andamento (para abrir sem sinal).
  Future<List<RouteDetail>> running() async {
    final rows = await _db.select(_db.runRoutes).get();
    final out = <RouteDetail>[];
    for (final row in rows) {
      final r = await local(row.id);
      if (r != null && r.isRunning) out.add(r);
    }
    return out;
  }

  /// Quantas ações ainda não chegaram ao servidor.
  Stream<int> pendingCount() {
    final count = _db.outboxItems.seq.count();
    return (_db.selectOnly(
      _db.outboxItems,
    )..addColumns([count])).map((row) => row.read(count) ?? 0).watchSingle();
  }

  Future<void> start(String routeId) =>
      _enqueue(RunChange.start, routeId: routeId);

  Future<void> finish(String routeId) =>
      _enqueue(RunChange.finish, routeId: routeId);

  /// Entregue, não entregue (com motivo), pulada; "pending" desfaz (ADR-022).
  Future<void> complete(
    String routeId,
    String stopId, {
    required String status,
    String? failureReason,
    String? notes,
    String? photoPath,
  }) => _enqueue(
    RunChange.complete,
    routeId: routeId,
    stopId: stopId,
    data: {'status': status, 'failure_reason': ?failureReason, 'notes': ?notes},
    photoPath: photoPath,
  );

  Future<void> _enqueue(
    String type, {
    required String routeId,
    String? stopId,
    Map<String, dynamic> data = const {},
    String? photoPath,
  }) async {
    await _db
        .into(_db.outboxItems)
        .insert(
          OutboxItemsCompanion.insert(
            changeId: _newId(),
            type: type,
            routeId: routeId,
            stopId: Value(stopId),
            data: jsonEncode(data),
            clientUpdatedAt: _clock(),
            photoPath: Value(photoPath),
          ),
        );
    _sync.kick();
  }
}

/// Mudanças na fila, na ordem em que aconteceram.
Future<List<RunChange>> pending(
  AppDatabase db, {
  String? routeId,
  int? limit,
}) async {
  final q = db.select(db.outboxItems)
    ..orderBy([(t) => OrderingTerm.asc(t.seq)]);
  if (routeId != null) q.where((t) => t.routeId.equals(routeId));
  if (limit != null) q.limit(limit);
  return [
    for (final row in await q.get())
      RunChange(
        id: row.changeId,
        type: row.type,
        routeId: row.routeId,
        stopId: row.stopId,
        data: jsonDecode(row.data) as Map<String, dynamic>,
        at: row.clientUpdatedAt,
        photoPath: row.photoPath,
        photoKey: row.photoKey,
      ),
  ];
}

Future<void> save(AppDatabase db, RouteDetail route) => db
    .into(db.runRoutes)
    .insertOnConflictUpdate(
      RunRoutesCompanion.insert(
        id: route.id,
        json: jsonEncode(route.toJson()),
        savedAt: DateTime.now(),
      ),
    );

RouteDetail _decode(String json) =>
    RouteDetail.fromJson(jsonDecode(json) as Map<String, dynamic>);

final runRepositoryProvider = Provider<RunRepository>(
  (ref) => RunRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(syncApiProvider),
    ref.watch(syncServiceProvider),
  ),
);
