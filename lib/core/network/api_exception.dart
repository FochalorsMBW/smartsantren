import 'package:dio/dio.dart';

enum ApiFailureType {
  unauthorized,
  forbidden,
  validation,
  maintenance,
  timeout,
  offline,
  server,
  configuration,
  unknown,
}

class ApiException implements Exception {
  const ApiException({
    required this.type,
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
  });

  final ApiFailureType type;
  final String message;
  final int? statusCode;
  final Map<String, List<String>> fieldErrors;

  factory ApiException.fromDio(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return const ApiException(
        type: ApiFailureType.timeout,
        message: 'Koneksi ke server terlalu lama. Coba lagi.',
      );
    }
    if (error.type == DioExceptionType.connectionError) {
      return const ApiException(
        type: ApiFailureType.offline,
        message: 'Server tidak dapat dijangkau. Periksa koneksi internet.',
      );
    }

    final status = error.response?.statusCode;
    final statusValue = status ?? 0;
    final data = error.response?.data;
    final message =
        data is Map<String, dynamic> && data['message'] is String
            ? data['message'] as String
            : 'Terjadi kesalahan saat menghubungi server.';
    final rawErrors =
        data is Map<String, dynamic> && data['errors'] is Map
            ? data['errors'] as Map
            : const {};
    final errors = <String, List<String>>{
      for (final entry in rawErrors.entries)
        entry.key.toString(): switch (entry.value) {
          List value => value.map((item) => item.toString()).toList(),
          final value => [value.toString()],
        },
    };

    return ApiException(
      type: switch (statusValue) {
        401 => ApiFailureType.unauthorized,
        403 => ApiFailureType.forbidden,
        422 => ApiFailureType.validation,
        503 => ApiFailureType.maintenance,
        >= 500 => ApiFailureType.server,
        _ => ApiFailureType.unknown,
      },
      message: message,
      statusCode: status,
      fieldErrors: errors,
    );
  }

  @override
  String toString() => message;
}
