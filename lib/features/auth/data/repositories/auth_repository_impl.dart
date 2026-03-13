import 'package:dartz/dartz.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/models/user_model.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../mentor/data/datasources/mock_santri_datasource.dart';

/// Implementation of the [AuthRepository].
/// This class resides in the [Data Layer] to coordinate between local and remote data sources.
class AuthRepositoryImpl implements AuthRepository {
  final SecureStorageService secureStorage;
  final _mockDataSource = MockSantriDataSource();

  AuthRepositoryImpl({required this.secureStorage});

  @override
  Future<Either<Exception, User>> login(String email, String password) async {
    try {
      // Look up user in mock data source by email
      final userMatch = _mockDataSource.users.firstWhere(
        (u) => u.email?.toLowerCase() == email.toLowerCase(),
        orElse: () => UserModel(
          id: '1',
          name: email.contains('admin') ? 'Admin Pusat' : 'Ahmad Syafiq',
          email: email,
          role: email.contains('admin') ? UserRole.admin : (email.contains('mentor') ? UserRole.mentor : UserRole.santri),
        ),
      );

      final userModel = User(
        id: userMatch.id,
        name: userMatch.name,
        role: userMatch.role,
        token: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...',
      );

      return Right(userModel);
    } catch (e) {
      return Left(Exception('Login Failed: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Exception, User>> biometricLogin() async {
    try {
      // 1. Prompt native biometric auth (FaceID / Fingerprint)
      final isAuthenticated = await Future.value(true); // MOCK

      if (!isAuthenticated) {
        return Left(Exception('Biometric Authentication Failed'));
      }

      // After biometric success, rely on cached session.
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
      final roleName = await secureStorage.getUserRole();

      if (token == null || token.isEmpty) {
        return Left(Exception('No user session found'));
      }

      // Reconstruct a more accurate User from mock data based on role
      UserRole role = UserRole.santri;
      if (roleName == 'admin') role = UserRole.admin;
      if (roleName == 'mentor') role = UserRole.mentor;

      // Try to find a representative user for the role
      final defaultUser = _mockDataSource.users.firstWhere(
        (u) => u.role == role,
        orElse: () => _mockDataSource.users.first,
      );

      final cachedUser = User(
        id: defaultUser.id,
        name: defaultUser.name,
        role: role,
        token: token,
      );

      return Right(cachedUser);
    } catch (e) {
      return Left(Exception('No user session found'));
    }
  }
}
