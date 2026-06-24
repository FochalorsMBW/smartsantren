import 'package:dartz/dartz.dart';
import '../../data/models/user_model.dart';

/// User Entity representing the authenticated user.
class User {
  final String id;
  final String name;
  final String? email;
  final UserRole role;
  final String token;
  final Map<String, String> personalia;

  User({
    required this.id,
    required this.name,
    this.email,
    required this.role,
    required this.token,
    this.personalia = const {},
  });
}

/// Abstract AuthRepository defining the contract for Authentication.
/// This abstraction resides in the [Domain Layer].
abstract class AuthRepository {
  /// Authenticates a user with email and password, returning a [User] or Exception.
  /// Handles Multi-Role identification after login.
  Future<Either<Exception, User>> login(String email, String password);

  /// Authenticates using Biometrics (FaceID/Fingerprint) if enabled.
  Future<Either<Exception, User>> biometricLogin();

  /// Logs the user out and clears the local secure storage.
  Future<Either<Exception, void>> logout();

  /// Checks if a user is currently logged in (cached token validation).
  Future<Either<Exception, User>> checkLoggedInStatus();

  Future<Either<Exception, User>> updateProfile(Map<String, dynamic> data);

  Future<Either<Exception, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}
