import 'dart:convert';

import 'package:dartz/dartz.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/models/user_model.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../mentor/domain/repositories/santri_repository.dart';
import '../../../mentor/data/repositories/santri_repository_impl.dart';

/// Implementation of the [AuthRepository].
/// This class resides in the [Data Layer] to coordinate between local and remote data sources.
class AuthRepositoryImpl implements AuthRepository {
  final SecureStorageService secureStorage;
  final SantriRepository santriRepository;
  static const _mockJwt = 'mock-smartsantren-session-token';

  static const Map<String, String> _emailAliases = {
    'admin@smartsantren.com': 'admin@smartsantren.id',
    'mentor@smartsantren.com': 'demo_mentor@smartsantren.id',
    'mentor@smartsantren.id': 'demo_mentor@smartsantren.id',
    'santri@smartsantren.com': 'santri@smartsantren.id',
  };

  AuthRepositoryImpl({
    required this.secureStorage,
    SantriRepository? santriRepository,
  }) : santriRepository = santriRepository ?? SantriRepositoryImpl();

  @override
  Future<Either<Exception, User>> login(String email, String password) async {
    try {
      final normalizedEmail = _normalizeEmail(email);
      final normalizedPassword = password.trim();

      if (normalizedEmail.isEmpty || normalizedPassword.isEmpty) {
        return Left(Exception('Email dan password wajib diisi'));
      }

      final userMatch = _findUserByEmail(normalizedEmail);
      if (userMatch == null) {
        return Left(Exception('Email tidak terdaftar'));
      }

      if (!_isValidMockPassword(userMatch, normalizedPassword)) {
        return Left(Exception('Email atau password salah'));
      }

      return Right(_toDomainUser(userMatch, token: _mockJwt));
    } catch (e) {
      return Left(Exception('Login Failed: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Exception, User>> biometricLogin() async {
    try {
      return await checkLoggedInStatus();
    } catch (e) {
      return Left(Exception('Biometric Error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Exception, void>> logout() async {
    try {
      return Right(null);
    } catch (e) {
      return Left(Exception('Logout failed'));
    }
  }

  @override
  Future<Either<Exception, User>> checkLoggedInStatus() async {
    try {
      final token = await secureStorage.getToken();
      final currentUserJson = await secureStorage.getCurrentUserJson();
      final roleName = await secureStorage.getUserRole();

      if (token == null || token.isEmpty) {
        return Left(Exception('No user session found'));
      }

      if (currentUserJson != null && currentUserJson.isNotEmpty) {
        final decoded = jsonDecode(currentUserJson) as Map<String, dynamic>;
        final currentUser = UserModel.fromJson(decoded);

        // Always try to sync with repository version to pick up changes
        final repoUser = _findUserByEmail(currentUser.email ?? '');
        if (repoUser != null) {
          return Right(_toDomainUser(repoUser, token: token));
        }

        return Right(_toDomainUser(currentUser, token: token));
      }

      UserRole role = UserRole.santri;
      if (roleName == 'admin') role = UserRole.admin;
      if (roleName == 'mentor') role = UserRole.mentor;

      final fallbackUser = santriRepository.users.firstWhere(
        (u) => u.role == role,
        orElse: () => santriRepository.users.first,
      );

      return Right(_toDomainUser(fallbackUser, token: token));
    } catch (e) {
      return Left(Exception('No user session found'));
    }
  }

  User _toDomainUser(UserModel user, {required String token}) {
    return User(
      id: user.id,
      name: user.name,
      email: user.email,
      role: user.role,
      token: token,
      personalia: user.personalia,
    );
  }

  String _normalizeEmail(String email) {
    final normalized = email.trim().toLowerCase();
    return _emailAliases[normalized] ?? normalized;
  }

  UserModel? _findUserByEmail(String email) {
    for (final user in santriRepository.users) {
      if ((user.email ?? '').toLowerCase() == email.toLowerCase()) {
        return user;
      }
    }
    return null;
  }

  bool _isValidMockPassword(UserModel user, String password) {
    final savedPassword = user.personalia['password'];
    if (savedPassword != null && savedPassword.isNotEmpty) {
      return savedPassword == password;
    }

    if (password == 'password123') {
      return true;
    }

    return switch (user.role) {
      UserRole.admin => password == 'admin123',
      UserRole.mentor => password == 'mentor123',
      UserRole.santri => password == 'santri123',
    };
  }
}
