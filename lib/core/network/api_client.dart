import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../services/secure_storage_service.dart';
import 'api_exception.dart';

/// Centralized API Client for the application (Clean Architecture Data Layer)
class ApiClient {
  static const String configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );
  static String get baseUrl =>
      configuredBaseUrl.isEmpty
          ? 'http://127.0.0.1:8000/api/v1'
          : configuredBaseUrl;
  static const int connectTimeout = 15000;
  static const int receiveTimeout = 15000;

  late Dio _dio;
  final SecureStorageService secureStorage;
  final VoidCallback? onUnauthorized;

  ApiClient({required this.secureStorage, this.onUnauthorized}) {
    if (kReleaseMode &&
        (configuredBaseUrl.isEmpty ||
            configuredBaseUrl.contains('example.com'))) {
      throw StateError(
        'API_BASE_URL wajib diisi untuk build release SmartSantren.',
      );
    }
    BaseOptions options = BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(milliseconds: connectTimeout),
      receiveTimeout: const Duration(milliseconds: receiveTimeout),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    _dio = Dio(options);

    // Menambahkan Interceptor untuk menyisipkan Bearer Token secara dinamis
    // dan menangani error secara terpusat (seperti token expired -> auto logout)
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Ambil token dari secure storage (EncryptionService)
          final token = await secureStorage.getToken();

          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          // Logik intercept response jika diperlukan
          return handler.next(response);
        },
        onError: (DioException e, handler) async {
          // Terpusat handling, contoh: jika 401 Unauthorized, trigger Global Logout
          if (e.response?.statusCode == 401) {
            // Token invalid or expired — clear storage and trigger global logout
            await secureStorage.deleteAll();
            onUnauthorized?.call();
          }
          return handler.reject(
            DioException(
              requestOptions: e.requestOptions,
              response: e.response,
              type: e.type,
              error: ApiException.fromDio(e),
              message: ApiException.fromDio(e).message,
            ),
          );
        },
      ),
    );

    // Hanya aktif saat debug mode (hindari log token/PII di production)
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          logPrint: (obj) => debugPrint('[API] $obj'),
        ),
      );
    }
  }

  /// Expose the configured Dio instance
  Dio get instance => _dio;

  static ApiException normalizeError(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) {
      if (error.error is ApiException) return error.error! as ApiException;
      return ApiException.fromDio(error);
    }
    return ApiException(
      type: ApiFailureType.unknown,
      message: error.toString(),
    );
  }
}
