import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../domain/me.dart';

class MeRepository {
  MeRepository(this._api);

  final ApiClient _api;

  Future<Me> get() async =>
      Me.fromJson(await _api.get<Map<String, dynamic>>('/v1/me'));

  /// Ex.: {'locale': 'es'} ou {'prefs': {'units': 'mi'}}. nav_app 'auto' = automático.
  Future<Me> patch(Map<String, dynamic> body) async =>
      Me.fromJson(await _api.patch<Map<String, dynamic>>('/v1/me', data: body));

  /// RF-04: conta, rotas e paradas em JSON.
  Future<Map<String, dynamic>> export() =>
      _api.get<Map<String, dynamic>>('/v1/me/export');

  /// RF-03.
  Future<void> delete() => _api.delete('/v1/me');
}

final meRepositoryProvider = Provider<MeRepository>(
  (ref) => MeRepository(ref.watch(apiClientProvider)),
);
