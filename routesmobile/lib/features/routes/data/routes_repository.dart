import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../domain/route_summary.dart';

class RoutesRepository {
  RoutesRepository(this._api);

  final ApiClient _api;

  Future<List<RouteSummary>> list() async {
    final data = await _api.get<List<dynamic>>('/v1/routes');
    return [
      for (final item in data)
        RouteSummary.fromJson(item as Map<String, dynamic>),
    ];
  }

  /// Cria a rota e devolve o id.
  Future<String> create(String name) async {
    final data = await _api.post<Map<String, dynamic>>(
      '/v1/routes',
      data: {'name': name, 'end_mode': 'none'},
    );
    return data['id'] as String;
  }

  Future<void> rename(String id, String name) =>
      _api.patch<Map<String, dynamic>>('/v1/routes/$id', data: {'name': name});

  /// RF-10. Devolve o id da cópia.
  Future<String> duplicate(String id) async =>
      (await _api.post<Map<String, dynamic>>('/v1/routes/$id/duplicate'))['id']
          as String;

  Future<void> delete(String id) => _api.delete('/v1/routes/$id');
}

final routesRepositoryProvider = Provider<RoutesRepository>(
  (ref) => RoutesRepository(ref.watch(apiClientProvider)),
);
