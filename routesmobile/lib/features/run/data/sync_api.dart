import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../routes/data/route_repository.dart';
import '../../routes/domain/route_detail.dart';

/// O que a sincronização precisa do servidor (separado para os testes usarem um falso).
abstract class SyncApi {
  /// POST /v1/sync. Devolve o status de cada mudança: applied | stale | rejected.
  Future<Map<String, String>> sync(List<Map<String, dynamic>> changes);

  Future<RouteDetail> fetchRoute(String routeId);

  /// Envia a foto direto ao armazenamento (URL pré-assinada) e devolve a chave.
  Future<String> uploadPhoto(String stopId, String path);
}

class HttpSyncApi implements SyncApi {
  HttpSyncApi(this._api, this._routes, {Dio? upload})
    : _upload =
          upload ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              sendTimeout: const Duration(seconds: 60),
            ),
          );

  final ApiClient _api;
  final RouteRepository _routes;
  // Sem os cabeçalhos da API: a URL já é assinada e um token a mais quebraria a assinatura.
  final Dio _upload;

  @override
  Future<Map<String, String>> sync(List<Map<String, dynamic>> changes) async {
    final data = await _api.post<Map<String, dynamic>>(
      '/v1/sync',
      data: {'changes': changes},
    );
    return {
      for (final r in data['results'] as List)
        (r as Map)['id'] as String: r['status'] as String,
    };
  }

  @override
  Future<RouteDetail> fetchRoute(String routeId) => _routes.get(routeId);

  @override
  Future<String> uploadPhoto(String stopId, String path) async {
    final type = path.toLowerCase().endsWith('.webp')
        ? 'image/webp'
        : 'image/jpeg';
    final target = await _api.post<Map<String, dynamic>>(
      '/v1/stops/$stopId/photo-url',
      data: {'content_type': type},
    );
    final file = File(path);
    await _upload.put<void>(
      target['upload_url'] as String,
      data: file.openRead(),
      options: Options(
        headers: {
          Headers.contentTypeHeader: type,
          Headers.contentLengthHeader: await file.length(),
        },
      ),
    );
    return target['key'] as String;
  }
}

final syncApiProvider = Provider<SyncApi>(
  (ref) => HttpSyncApi(
    ref.watch(apiClientProvider),
    ref.watch(routeRepositoryProvider),
  ),
);
