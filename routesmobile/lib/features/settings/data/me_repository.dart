import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_error.dart';
import '../../../core/prefs.dart';
import '../domain/me.dart';

class MeRepository {
  MeRepository(this._api, {this.cache});

  final ApiClient _api;
  final SharedPreferences? cache; // última versão, para usar sem sinal
  static const _key = 'me_cache';

  Future<Me> get() async {
    try {
      final data = await _api.get<Map<String, dynamic>>('/v1/me');
      await cache?.setString(_key, jsonEncode(data));
      return Me.fromJson(data);
    } on ApiError catch (e) {
      final saved = cache?.getString(_key);
      if (!e.isNetwork || saved == null) rethrow;
      return Me.fromJson(jsonDecode(saved) as Map<String, dynamic>);
    }
  }

  /// Ex.: {'locale': 'es'} ou {'prefs': {'units': 'mi'}}. nav_app 'auto' = automático.
  Future<Me> patch(Map<String, dynamic> body) async {
    final data = await _api.patch<Map<String, dynamic>>('/v1/me', data: body);
    await cache?.setString(_key, jsonEncode(data));
    return Me.fromJson(data);
  }

  /// RF-04: conta, rotas e paradas em JSON.
  Future<Map<String, dynamic>> export() =>
      _api.get<Map<String, dynamic>>('/v1/me/export');

  /// RF-03.
  Future<void> delete() => _api.delete('/v1/me');
}

final meRepositoryProvider = Provider<MeRepository>(
  (ref) => MeRepository(
    ref.watch(apiClientProvider),
    cache: ref.watch(prefsProvider),
  ),
);
