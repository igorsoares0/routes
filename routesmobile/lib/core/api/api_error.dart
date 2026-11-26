import 'package:dio/dio.dart';

/// Erro da API no formato do doc §14: {"error": {"code", "message", "details"}}.
/// A tela mostra o texto traduzido do [code]; [message] serve só para depuração.
class ApiError implements Exception {
  ApiError(this.code, {this.message, this.details = const {}, this.status});

  final String code;
  final String? message;
  final Map<String, dynamic> details;
  final int? status;

  /// Sem resposta do servidor (sem sinal, API fora, tempo esgotado).
  bool get isNetwork => code == 'network_error';

  factory ApiError.fromDio(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['error'] is Map) {
      final err = data['error'] as Map;
      return ApiError(
        err['code'] as String? ?? 'unknown',
        message: err['message'] as String?,
        details: Map<String, dynamic>.from(err['details'] as Map? ?? {}),
        status: e.response?.statusCode,
      );
    }
    if (e.response == null) {
      return ApiError('network_error', message: e.message);
    }
    return ApiError('unknown', status: e.response?.statusCode);
  }

  @override
  String toString() => 'ApiError($code, $status, $message)';
}
