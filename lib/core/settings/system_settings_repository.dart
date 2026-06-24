import '../network/api_client.dart';
import '../network/result.dart';

class AccessSnapshot {
  const AccessSnapshot({
    required this.permissions,
    required this.maintenanceMode,
  });

  final Map<String, bool> permissions;
  final bool maintenanceMode;
}

class SystemSettingsRepository {
  const SystemSettingsRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<Result<AccessSnapshot>> fetchSessionAccess() async {
    try {
      final response = await _apiClient.instance.get<Map<String, dynamic>>(
        '/auth/me',
      );
      return Success(
        AccessSnapshot(
          permissions: _permissionMap(response.data?['permissions']),
          maintenanceMode: response.data?['maintenance_mode'] == true,
        ),
      );
    } catch (error) {
      return Failure(ApiClient.normalizeError(error));
    }
  }

  Future<Result<Map<String, bool>>> fetchAdminAccessSettings() async {
    try {
      final response = await _apiClient.instance.get<Map<String, dynamic>>(
        '/admin/settings/access',
      );
      return Success({
        for (final item
            in (response.data?['items'] as List? ?? const []).whereType<Map>())
          item['key'].toString(): item['value_bool'] == true,
      });
    } catch (error) {
      return Failure(ApiClient.normalizeError(error));
    }
  }

  Future<Result<Map<String, dynamic>>> fetchPondokSettings() async {
    try {
      final response = await _apiClient.instance.get<Map<String, dynamic>>(
        '/admin/settings/pondok',
      );
      return Success(
        response.data?['data'] is Map
            ? Map<String, dynamic>.from(response.data!['data'] as Map)
            : const <String, dynamic>{},
      );
    } catch (error) {
      return Failure(ApiClient.normalizeError(error));
    }
  }

  Future<Result<void>> updatePondokSettings(Map<String, dynamic> data) async {
    try {
      await _apiClient.instance.put<void>('/admin/settings/pondok', data: data);
      return const Success(null);
    } catch (error) {
      return Failure(ApiClient.normalizeError(error));
    }
  }

  Future<Result<void>> updatePermission(String key, bool value) async {
    try {
      await _apiClient.instance.put<void>(
        '/admin/settings/access',
        data: {
          'settings': [
            {'key': key, 'value_bool': value},
          ],
        },
      );
      return const Success(null);
    } catch (error) {
      return Failure(ApiClient.normalizeError(error));
    }
  }

  Map<String, bool> _permissionMap(Object? raw) {
    if (raw is! Map) return const {};
    return {
      for (final entry in raw.entries)
        entry.key.toString(): entry.value == true,
    };
  }
}
