import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/env.dart';
import '../auth/auth_service.dart';
import '../locale.dart';
import 'api_error.dart';

/// Cliente HTTP da API v1. Erros saem sempre como [ApiError].
///
/// Cada chamada leva o token do Firebase, o idioma e o país do celular (doc §16).
/// Em 401, renova o token e repete uma vez.
class ApiClient {
  ApiClient({
    Dio? dio,
    Future<String?> Function({bool forceRefresh})? token,
    String Function()? locale,
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: Env.apiBaseUrl,
               connectTimeout: const Duration(seconds: 10),
               receiveTimeout: const Duration(seconds: 60),
               headers: {'Accept': 'application/json'},
             ),
           ) {
    _dio.interceptors.add(
      QueuedInterceptorsWrapper(
        onRequest: (options, handler) async {
          final t = await token?.call();
          if (t != null) options.headers['Authorization'] = 'Bearer $t';
          if (locale != null) options.headers['Accept-Language'] = locale();
          final country = PlatformDispatcher.instance.locale.countryCode;
          if (country != null) options.headers['X-Country'] = country;
          handler.next(options);
        },
        onError: (e, handler) async {
          final retried = e.requestOptions.extra['retried'] == true;
          if (e.response?.statusCode == 401 && token != null && !retried) {
            final fresh = await token(forceRefresh: true);
            if (fresh != null) {
              final opts = e.requestOptions
                ..headers['Authorization'] = 'Bearer $fresh'
                ..extra['retried'] = true;
              try {
                return handler.resolve(await _dio.fetch<dynamic>(opts));
              } on DioException catch (again) {
                return handler.next(again);
              }
            }
          }
          handler.next(e);
        },
      ),
    );
  }

  final Dio _dio;

  Future<T> get<T>(String path) => _send(() => _dio.get<T>(path));

  Future<T> post<T>(String path, {Object? data}) =>
      _send(() => _dio.post<T>(path, data: data));

  Future<T> patch<T>(String path, {Object? data}) =>
      _send(() => _dio.patch<T>(path, data: data));

  Future<T> put<T>(String path, {Object? data}) =>
      _send(() => _dio.put<T>(path, data: data));

  Future<void> delete(String path) => _send(() => _dio.delete<void>(path));

  Future<T> _send<T>(Future<Response<T>> Function() call) async {
    try {
      return (await call()).data as T;
    } on DioException catch (e) {
      throw ApiError.fromDio(e);
    }
  }
}

final apiClientProvider = Provider<ApiClient>((ref) {
  final auth = ref.watch(authServiceProvider);
  return ApiClient(
    token: auth.idToken,
    locale: () => apiLocale(ref.read(localeProvider)),
  );
});
