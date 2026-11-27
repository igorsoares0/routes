import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_error.dart';
import '../../address/data/suggest_repository.dart';
import '../domain/route_detail.dart';

/// Rota completa e suas paradas (doc §14).
class RouteRepository {
  RouteRepository(this._api, {this.pollEvery = const Duration(seconds: 1)});

  final ApiClient _api;
  final Duration pollEvery;

  Future<RouteDetail> get(String id) async => RouteDetail.fromJson(
    await _api.get<Map<String, dynamic>>('/v1/routes/$id'),
  );

  Future<void> rename(String id, String name) =>
      _api.patch<Map<String, dynamic>>('/v1/routes/$id', data: {'name': name});

  /// PATCH /v1/routes/{id}: partida, chegada, horário de saída (doc §14).
  Future<RouteDetail> patch(String id, Map<String, dynamic> body) async =>
      RouteDetail.fromJson(
        await _api.patch<Map<String, dynamic>>('/v1/routes/$id', data: body),
      );

  /// Pede a otimização e devolve o job. Se a rota já estava otimizando, devolve o job em
  /// andamento (route_busy traz o id nos detalhes).
  ///
  /// [from] = reotimizar só o que falta a partir de onde o motorista está (rota em andamento).
  Future<int> optimize(String id, {LonLat? from}) async {
    try {
      final data = await _api.post<Map<String, dynamic>>(
        '/v1/routes/$id/optimize',
        data: from == null
            ? {'mode': 'full'}
            : {
                'mode': 'remaining',
                'from': {'lon': from.lon, 'lat': from.lat},
              },
      );
      return data['job_id'] as int;
    } on ApiError catch (e) {
      final running = e.details['job_id'];
      if (e.code == 'route_busy' && running is int) return running;
      rethrow;
    }
  }

  /// Status do job: queued | running | done | failed | canceled.
  Future<String> jobStatus(int jobId) async =>
      (await _api.get<Map<String, dynamic>>('/v1/jobs/$jobId'))['status']
          as String;

  Future<void> cancelJob(int jobId) =>
      _api.post<Map<String, dynamic>>('/v1/jobs/$jobId/cancel');

  /// Até 50 entradas a API responde na hora; acima disso cria um job e aqui esperamos
  /// ele terminar (consultando a cada [pollEvery]).
  Future<AddSummary> addStops(String routeId, List<String> addresses) async {
    final data = await _api.post<Map<String, dynamic>>(
      '/v1/routes/$routeId/stops',
      data: {
        'stops': [
          for (final a in addresses) {'raw_address': a},
        ],
      },
    );
    if (data.containsKey('summary')) {
      return AddSummary.fromJson(data['summary'] as Map<String, dynamic>);
    }
    final result = await waitForJob(data['job_id'] as int);
    return AddSummary(
      entries: result['entries'] as int,
      stops: result['stops'] as int,
      grouped: result['grouped'] as int,
    );
  }

  /// Parada escolhida no autocompletar: entra já localizada (sem nova consulta paga).
  Future<void> addPicked(String routeId, AddressSuggestion s) =>
      _api.post<Map<String, dynamic>>(
        '/v1/routes/$routeId/stops',
        data: {
          'stops': [
            {'raw_address': s.text, 'pick': s.toPick()},
          ],
        },
      );

  Future<Map<String, dynamic>> waitForJob(
    int jobId, {
    Duration timeout = const Duration(minutes: 3),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (true) {
      final job = await _api.get<Map<String, dynamic>>('/v1/jobs/$jobId');
      switch (job['status']) {
        case 'done':
          return Map<String, dynamic>.from(job['result'] as Map);
        case 'failed':
        case 'canceled':
          throw ApiError('job_${job['status']}');
      }
      if (DateTime.now().isAfter(deadline)) throw ApiError('job_timeout');
      await Future<void>.delayed(pollEvery);
    }
  }

  /// RF-34: ordem escolhida à mão; o servidor recalcula trechos e horários.
  Future<RouteDetail> setOrder(String id, List<String> stopIds) async =>
      RouteDetail.fromJson(
        await _api.put<Map<String, dynamic>>(
          '/v1/routes/$id/order',
          data: {'stop_ids': stopIds},
        ),
      );

  Future<Stop> patchStop(String stopId, Map<String, dynamic> body) async =>
      Stop.fromJson(
        await _api.patch<Map<String, dynamic>>('/v1/stops/$stopId', data: body),
      );

  Future<void> deleteStop(String stopId) => _api.delete('/v1/stops/$stopId');

  Future<void> ungroup(String stopId) =>
      _api.post<List<dynamic>>('/v1/stops/$stopId/ungroup');
}

final routeRepositoryProvider = Provider<RouteRepository>(
  (ref) => RouteRepository(ref.watch(apiClientProvider)),
);
