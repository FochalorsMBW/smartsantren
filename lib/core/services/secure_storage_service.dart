import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Service to securely store and retrieve sensitive data like JWT tokens
class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService()
    : _storage = const FlutterSecureStorage(
        iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
      );

  /// Key definitions
  static const String _keyAccessSettings = 'access_settings';
  static const String _keyCurrentUser = 'current_user';

  /// Save Access Settings (JSON string)
  Future<void> saveAccessState(String json) async {
    await _storage.write(key: _keyAccessSettings, value: json);
  }

  /// Get Access Settings
  Future<String?> getAccessState() async {
    return await _storage.read(key: _keyAccessSettings);
  }

  /// Save the serialized authenticated user.
  Future<void> saveCurrentUserJson(String json) async {
    await _storage.write(key: _keyCurrentUser, value: json);
  }

  /// Get the serialized authenticated user.
  Future<String?> getCurrentUserJson() async {
    return await _storage.read(key: _keyCurrentUser);
  }

  /// Save JWT Token
  static const String _keyJwtToken = 'jwt_token';
  static const String _keyUserRole = 'user_role';

  /// Save JWT Token
  Future<void> saveToken(String token) async {
    await _storage.write(key: _keyJwtToken, value: token);
  }

  /// Get JWT Token
  Future<String?> getToken() async {
    return await _storage.read(key: _keyJwtToken);
  }

  /// Delete Token (Logout)
  Future<void> deleteToken() async {
    await _storage.delete(key: _keyJwtToken);
  }

  /// Save User Role
  Future<void> saveUserRole(String role) async {
    await _storage.write(key: _keyUserRole, value: role);
  }

  /// Get User Role
  Future<String?> getUserRole() async {
    return await _storage.read(key: _keyUserRole);
  }

  /// Delete All Data
  Future<void> deleteAll() async {
    await _storage.deleteAll();
  }
}
