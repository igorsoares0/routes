import 'dart:async';

import 'package:routesmobile/core/api/api_error.dart';
import 'package:routesmobile/features/routes/domain/route_detail.dart';
import 'package:routesmobile/features/run/data/photo_service.dart';
import 'package:routesmobile/features/run/data/run_repository.dart';
import 'package:routesmobile/features/run/data/sync_api.dart';
import 'package:routesmobile/features/run/domain/run_change.dart';

/// Rota otimizada com 3 paradas: a (1), b (2), c (3); trechos partida→a→b→c→volta.
RouteDetail optimizedRoute({String id = 'r1', String status = 'optimized'}) =>
    RouteDetail(
      id: id,
      name: 'Quarta',
      status: status,
      timezone: 'America/Sao_Paulo',
      totalDistanceM: 4000,
      originalDistanceM: 5000,
      stops: [
        for (final (i, s) in ['a', 'b', 'c'].indexed)
          Stop(
            id: s,
            rawAddress: 'Rua $s, ${i + 1}0',
            sequence: i + 1,
            location: LonLat(lon: -51.1 + i / 100, lat: -29.7),
          ),
      ],
      legs: [
        for (final (i, (from, to)) in [
          (null, 'a'),
          ('a', 'b'),
          ('b', 'c'),
          ('c', null),
        ].indexed)
          Leg(
            idx: i,
            fromStopId: from,
            toStopId: to,
            polyline6: '',
            distanceM: 1000,
            durationS: 120,
          ),
      ],
    );

/// Servidor falso: aplica as mudanças com as mesmas regras e pode ficar "sem sinal".
class FakeSyncApi implements SyncApi {
  FakeSyncApi(RouteDetail route) : routes = {route.id: route};

  final Map<String, RouteDetail> routes;
  bool online = true;
  bool failFetch = false; // resposta do /sync chega, mas o GET da rota cai
  final applied = <String>[]; // ids de mudança aplicados (reenvio repete o id)
  final syncCalls = <List<Map<String, dynamic>>>[];
  final uploads = <String>[];

  void _net() {
    if (!online) throw ApiError('network_error');
  }

  @override
  Future<Map<String, String>> sync(List<Map<String, dynamic>> changes) async {
    _net();
    syncCalls.add(changes);
    final out = <String, String>{};
    for (final c in changes) {
      final routeId =
          c['route_id'] as String? ??
          routes.values
              .where((r) => r.stops.any((s) => s.id == c['stop_id']))
              .firstOrNull
              ?.id;
      if (routeId == null || !routes.containsKey(routeId)) {
        out[c['id'] as String] = 'rejected'; // not_found, como o servidor
        continue;
      }
      final data = Map<String, dynamic>.from(c['data'] as Map);
      routes[routeId] = applyChanges(routes[routeId]!, [
        RunChange(
          id: c['id'] as String,
          type: c['type'] as String,
          routeId: routeId,
          stopId: c['stop_id'] as String?,
          data: data,
          at: DateTime.parse(c['client_updated_at'] as String),
          photoKey: data['photo_key'] as String?,
        ),
      ]);
      applied.add(c['id'] as String);
      out[c['id'] as String] = 'applied';
    }
    return out;
  }

  @override
  Future<RouteDetail> fetchRoute(String routeId) async {
    _net();
    if (failFetch) throw ApiError('network_error');
    final r = routes[routeId];
    if (r == null) throw ApiError('not_found', status: 404);
    return r;
  }

  @override
  Future<String> uploadPhoto(String stopId, String path) async {
    _net();
    uploads.add(path);
    return 'proofs/u/r1/$stopId.webp';
  }
}

/// Execução falsa para testes de tela: guarda as ações e aplica com as regras reais.
class FakeRunRepository implements RunRepository {
  FakeRunRepository(this.server, {this.pending = 0});

  RouteDetail server;
  RouteDetail? saved;
  int pending;
  final changes = <RunChange>[];
  final _updates = StreamController<void>.broadcast();
  var _n = 0;

  RouteDetail? get current =>
      saved == null ? null : applyChanges(saved!, changes);

  void _add(
    String type, {
    String? stopId,
    Map<String, dynamic>? data,
    String? photoPath,
  }) {
    changes.add(
      RunChange(
        id: 'c${_n++}',
        type: type,
        routeId: server.id,
        stopId: stopId,
        data: data ?? const {},
        at: DateTime(2026, 11, 25, 9, _n),
        photoPath: photoPath,
      ),
    );
    _updates.add(null);
  }

  @override
  Future<RouteDetail?> download(String routeId) async {
    saved = server;
    _updates.add(null);
    return current;
  }

  @override
  Future<RouteDetail?> local(String routeId) async => current;

  @override
  Stream<RouteDetail?> watch(String routeId) => Stream.multi((c) {
    c.add(current);
    final sub = _updates.stream.listen((_) => c.add(current));
    c.onCancel = sub.cancel;
  });

  @override
  Future<List<RouteDetail>> running() async => [
    if (current case final r? when r.isRunning) r,
  ];

  @override
  Stream<int> pendingCount() => Stream.value(pending);

  @override
  Future<void> start(String routeId) async => _add(RunChange.start);

  @override
  Future<void> finish(String routeId) async => _add(RunChange.finish);

  @override
  Future<void> complete(
    String routeId,
    String stopId, {
    required String status,
    String? failureReason,
    String? notes,
    String? photoPath,
  }) async => _add(
    RunChange.complete,
    stopId: stopId,
    data: {'status': status, 'failure_reason': ?failureReason, 'notes': ?notes},
    photoPath: photoPath,
  );
}

/// Câmera falsa: devolve um caminho e registra o que foi descartado.
class FakePhotos extends PhotoService {
  var _n = 0;
  final discarded = <String>[];

  @override
  Future<String?> take() async => 'C:/fotos/foto${_n++}.webp';

  @override
  Future<void> discard(String? path) async {
    if (path != null) discarded.add(path);
  }
}
