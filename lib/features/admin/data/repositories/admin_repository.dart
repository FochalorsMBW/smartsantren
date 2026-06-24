import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/result.dart';

class AdminRepository {
  const AdminRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<Result<Response<T>>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) => _capture(
    () => _apiClient.instance.get<T>(
      _adminPath(path),
      queryParameters: queryParameters,
    ),
  );

  Future<Result<Response<T>>> post<T>(String path, {Object? data}) =>
      _capture(() => _apiClient.instance.post<T>(_adminPath(path), data: data));

  Future<Result<Response<T>>> put<T>(String path, {Object? data}) =>
      _capture(() => _apiClient.instance.put<T>(_adminPath(path), data: data));

  Future<Result<Response<T>>> delete<T>(String path) =>
      _capture(() => _apiClient.instance.delete<T>(_adminPath(path)));

  Future<Result<Response<T>>> request<T>(
    String path, {
    Object? data,
    required String method,
  }) => _capture(
    () => _apiClient.instance.request<T>(
      _adminPath(path),
      data: data,
      options: Options(method: method),
    ),
  );

  String _adminPath(String path) {
    if (!path.startsWith('/admin/')) {
      throw ArgumentError.value(path, 'path', 'Admin route wajib /admin/*.');
    }
    return path;
  }

  Future<Result<Response<T>>> _capture<T>(
    Future<Response<T>> Function() operation,
  ) async {
    try {
      return Success(await operation());
    } catch (error) {
      return Failure(ApiClient.normalizeError(error));
    }
  }
}
