import 'dart:convert';

import 'package:dartz/dartz.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../domain/repositories/auth_repository.dart';
import '../dtos/api_user_dto.dart';
import '../models/user_model.dart';
import '../../../mentor/data/repositories/santri_repository_impl.dart';
import '../../../mentor/domain/repositories/santri_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this.secureStorage,
    this.apiClient,
    SantriRepository? santriRepository,
  }) : santriRepository = santriRepository ?? SantriRepositoryImpl();

  final SecureStorageService secureStorage;
  final ApiClient? apiClient;
  final SantriRepository santriRepository;

  static const _mockJwt = 'mock-smartsantren-session-token';
  static const _emailAliases = {
    'admin@smartsantren.com': 'admin@smartsantren.id',
    'mentor@smartsantren.com': 'demo_mentor@smartsantren.id',
    'mentor@smartsantren.id': 'demo_mentor@smartsantren.id',
    'santri@smartsantren.com': 'santri@smartsantren.id',
  };

  @override
  Future<Either<Exception, User>> login(String email, String password) async {
    if (apiClient == null) return _localLogin(email, password);
    try {
      final response = await apiClient!.instance.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'email': email.trim().toLowerCase(), 'password': password},
      );
      final data = response.data ?? const <String, dynamic>{};
      final token = data['token'] as String? ?? '';
      if (token.isEmpty) {
        throw const FormatException('Server tidak mengembalikan token.');
      }
      return Right(_mapUser(data['user'], token, data));
    } catch (error) {
      return Left(ApiClient.normalizeError(error));
    }
  }

  @override
  Future<Either<Exception, User>> checkLoggedInStatus() async {
    if (apiClient == null) return _localCheckLoggedInStatus();
    try {
      final token = await secureStorage.getToken();
      if (token == null || token.isEmpty) {
        return Left(Exception('Sesi tidak tersedia.'));
      }
      final response = await apiClient!.instance.get<Map<String, dynamic>>(
        '/auth/me',
      );
      final data = response.data ?? const <String, dynamic>{};
      return Right(_mapUser(data['user'], token, data));
    } catch (error) {
      return Left(ApiClient.normalizeError(error));
    }
  }

  @override
  Future<Either<Exception, void>> logout() async {
    if (apiClient == null) return const Right(null);
    try {
      await apiClient!.instance.post<void>('/auth/logout');
      return const Right(null);
    } catch (error) {
      return Left(ApiClient.normalizeError(error));
    }
  }

  @override
  Future<Either<Exception, User>> biometricLogin() async {
    return checkLoggedInStatus();
  }

  @override
  Future<Either<Exception, User>> updateProfile(
    Map<String, dynamic> data,
  ) async {
    if (apiClient == null) {
      final token = await secureStorage.getToken() ?? _mockJwt;
      final encoded = await secureStorage.getCurrentUserJson();
      if (encoded == null) return Left(Exception('Sesi tidak tersedia.'));
      final current = UserModel.fromJson(jsonDecode(encoded));
      final personalia = <String, String>{
        ...current.personalia,
        if (data['metadata'] is Map)
          for (final entry in (data['metadata'] as Map).entries)
            entry.key.toString(): entry.value?.toString() ?? '',
      };
      final updated = UserModel(
        id: current.id,
        name: data['name']?.toString() ?? current.name,
        email: current.email,
        role: current.role,
        personalia: personalia,
      );
      santriRepository.updateUserPersonalia(updated.id, {
        'name': updated.name,
        ...personalia,
      });
      return Right(_domainFromModel(updated, token));
    }
    try {
      final token = await secureStorage.getToken() ?? '';
      final response = await apiClient!.instance.patch<Map<String, dynamic>>(
        '/auth/profile',
        data: data,
      );
      return Right(
        _mapUser(response.data?['user'], token, const <String, dynamic>{}),
      );
    } catch (error) {
      return Left(ApiClient.normalizeError(error));
    }
  }

  @override
  Future<Either<Exception, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (apiClient == null) return const Right(null);
    try {
      await apiClient!.instance.post<void>(
        '/auth/change-password',
        data: {
          'current_password': currentPassword,
          'password': newPassword,
          'password_confirmation': newPassword,
        },
      );
      return const Right(null);
    } catch (error) {
      return Left(ApiClient.normalizeError(error));
    }
  }

  User _mapUser(Object? rawUser, String token, Map<String, dynamic> envelope) {
    return ApiUserDto.fromEnvelope(rawUser, envelope).toDomain(token);
  }

  Future<Either<Exception, User>> _localLogin(
    String email,
    String password,
  ) async {
    final normalized =
        _emailAliases[email.trim().toLowerCase()] ?? email.trim().toLowerCase();
    UserModel? match;
    for (final user in santriRepository.users) {
      if ((user.email ?? '').toLowerCase() == normalized) {
        match = user;
        break;
      }
    }
    if (match == null) return Left(Exception('Email tidak terdaftar'));
    final valid =
        password == 'password123' ||
        switch (match.role) {
          UserRole.admin => password == 'admin123',
          UserRole.mentor => password == 'mentor123',
          UserRole.santri => password == 'santri123',
        };
    if (!valid) return Left(Exception('Email atau password salah'));
    return Right(_domainFromModel(match, _mockJwt));
  }

  Future<Either<Exception, User>> _localCheckLoggedInStatus() async {
    final token = await secureStorage.getToken();
    final encoded = await secureStorage.getCurrentUserJson();
    if (token == null || encoded == null) {
      return Left(Exception('Sesi tidak tersedia.'));
    }
    try {
      return Right(
        _domainFromModel(UserModel.fromJson(jsonDecode(encoded)), token),
      );
    } catch (_) {
      return Left(Exception('Sesi tidak tersedia.'));
    }
  }

  User _domainFromModel(UserModel user, String token) => User(
    id: user.id,
    name: user.name,
    email: user.email,
    role: user.role,
    token: token,
    personalia: user.personalia,
  );
}
