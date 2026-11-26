import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/env.dart';
import 'api_error.dart';

/// Cliente HTTP da API v1. Erros saem sempre como [ApiError].
class ApiClient {
  ApiClient({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: Env.apiBaseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 60),
              headers: {'Accept': 'application/json'},
            ),
          );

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

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());
