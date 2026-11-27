import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error.dart';
import '../../../core/db/database.dart';
import '../../routes/domain/route_detail.dart';
import '../domain/run_change.dart';
import 'run_repository.dart';
import 'sync_api.dart';

/// Esvazia a fila de mudanças quando há sinal (doc §15).
///
/// Quando tenta: logo depois de cada ação, quando o sinal volta, quando o app volta para a
/// frente e a cada [retryEvery] enquanto sobrar algo.
///
/// Ordem segura: envia o lote → baixa a versão nova das rotas → só então tira os itens da
/// fila (tudo numa transação). Se cair no meio, o mesmo lote é reenviado; o servidor aceita
/// o reenvio sem efeito novo. Item "stale" ou "rejected" também sai: vale a versão do servidor.
class SyncService {
  SyncService(
    this._db,
    this._api, {
    this.batchSize = 100,
    this.retryEvery = const Duration(seconds: 30),
    Future<void> Function(String path)? deletePhoto,
  }) : deletePhoto = deletePhoto ?? _deleteFile;

  final Future<void> Function(String path) deletePhoto;

  final AppDatabase _db;
  final SyncApi _api;
  final int batchSize;
  final Duration retryEvery;

  Future<bool>? _running;
  bool _again = false;
  Timer? _timer;
  StreamSubscription<List<ConnectivityResult>>? _online;
  AppLifecycleListener? _lifecycle;

  /// Liga os gatilhos automáticos (no app; os testes chamam [syncNow] direto).
  void start() {
    _online = Connectivity().onConnectivityChanged.listen((r) {
      if (r.any((c) => c != ConnectivityResult.none)) kick();
    });
    _lifecycle = AppLifecycleListener(onResume: kick);
    _timer = Timer.periodic(retryEvery, (_) => kick());
    kick();
  }

  void kick() => unawaited(syncNow());

  /// Tenta enviar tudo. true = fila vazia no fim.
  Future<bool> syncNow() {
    if (_running != null) {
      _again = true; // chegou ação nova durante o envio: roda de novo no fim
      return _running!;
    }
    return _running = _drain().whenComplete(() {
      _running = null;
      if (_again) {
        _again = false;
        kick();
      }
    });
  }

  Future<bool> _drain() async {
    while (true) {
      final items = await pending(_db, limit: batchSize);
      if (items.isEmpty) return true;
      try {
        final batch = await _withPhotos(items);
        if (batch.isEmpty) return false;
        await _api.sync([for (final c in batch) c.toSync()]);
        final routes = {for (final c in batch) c.routeId};
        final fresh =
            <String, RouteDetail?>{}; // null = rota excluída em outro lugar
        for (final id in routes) {
          try {
            fresh[id] = await _api.fetchRoute(id);
          } on ApiError catch (e) {
            if (e.code != 'not_found') rethrow;
            fresh[id] = null;
          }
        }
        await _db.transaction(() async {
          for (final MapEntry(:key, :value) in fresh.entries) {
            if (value != null) {
              await save(_db, value);
            } else {
              await (_db.delete(
                _db.runRoutes,
              )..where((t) => t.id.equals(key))).go();
              await (_db.delete(
                _db.outboxItems,
              )..where((t) => t.routeId.equals(key))).go();
            }
          }
          await (_db.delete(
            _db.outboxItems,
          )..where((t) => t.changeId.isIn([for (final c in batch) c.id]))).go();
        });
        // Fotos já no armazenamento: libera o espaço no celular
        for (final c in batch) {
          if (c.photoPath != null) await deletePhoto(c.photoPath!);
        }
        if (batch.length < items.length) {
          return false; // parou numa foto sem sinal
        }
      } on ApiError catch (e) {
        if (!e.isNetwork) debugPrint('sync: ${e.code}');
        return false; // tenta de novo mais tarde, na mesma ordem
      }
    }
  }

  /// Sobe as fotos que faltam, na ordem. Devolve as mudanças prontas para enviar: para na
  /// primeira cuja foto não subiu (a ordem das ações não pode mudar).
  Future<List<RunChange>> _withPhotos(List<RunChange> items) async {
    final ready = <RunChange>[];
    for (final c in items) {
      if (!c.waitsForPhoto) {
        ready.add(c);
        continue;
      }
      try {
        final key = await _api.uploadPhoto(c.stopId!, c.photoPath!);
        await (_db.update(_db.outboxItems)
              ..where((t) => t.changeId.equals(c.id)))
            .write(OutboxItemsCompanion(photoKey: Value(key)));
        ready.add(_withKey(c, key));
      } catch (_) {
        break;
      }
    }
    return ready;
  }

  void dispose() {
    _timer?.cancel();
    _online?.cancel();
    _lifecycle?.dispose();
  }
}

Future<void> _deleteFile(String path) async {
  try {
    await File(path).delete();
  } catch (_) {
    // já apagado
  }
}

RunChange _withKey(RunChange c, String key) => RunChange(
  id: c.id,
  type: c.type,
  routeId: c.routeId,
  stopId: c.stopId,
  data: c.data,
  at: c.at,
  photoPath: c.photoPath,
  photoKey: key,
);

final syncServiceProvider = Provider<SyncService>((ref) {
  final s = SyncService(
    ref.watch(appDatabaseProvider),
    ref.watch(syncApiProvider),
  );
  ref.onDispose(s.dispose);
  return s;
});
