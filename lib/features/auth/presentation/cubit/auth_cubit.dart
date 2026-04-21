import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/models/user_model.dart' as model; // Import Model DTO
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository authRepository;
  final SecureStorageService secureStorage;

  AuthCubit({required this.authRepository, required this.secureStorage})
    : super(AuthInitial());

  /// Check if user is already logged in on App Startup
  Future<void> checkAuthStatus() async {
    emit(AuthLoading());
    try {
      final token = await secureStorage.getToken();
      if (token != null && token.isNotEmpty) {
        // Cek login status via Repo (Returns Either)
        final result = await authRepository.checkLoggedInStatus();

        result.fold(
          (failure) async {
            await secureStorage.deleteAll();
            emit(Unauthenticated());
          },
          (user) {
            // Mapped to DTO Model
            final userModel = model.UserModel(
              id: user.id,
              name: user.name,
              email: 'cached@user.com',
              role: model.UserRole.values.byName(user.role.name),
            );
            emit(Authenticated(userModel, user.token));
          },
        );
      } else {
        emit(Unauthenticated());
      }
    } catch (e) {
      emit(Unauthenticated());
    }
  }

  /// Perform Login Logic
  Future<void> login(String email, String password) async {
    emit(AuthLoading());

    final result = await authRepository.login(email, password);
    result.fold(
      (failure) {
        emit(AuthError(failure.toString()));
        emit(Unauthenticated());
      },
      (user) async {
        await secureStorage.saveToken(user.token);
        await secureStorage.saveUserRole(user.role.name);

        final userModel = model.UserModel(
          id: user.id,
          name: user.name,
          email: email,
          role: model.UserRole.values.byName(user.role.name),
        );
        emit(Authenticated(userModel, user.token));
      },
    );
  }

  /// Perform Biometric Login Logic
  Future<void> loginWithBiometrics() async {
    emit(AuthLoading());

    final result = await authRepository.biometricLogin();
    result.fold(
      (failure) {
        emit(AuthError(failure.toString()));
        emit(Unauthenticated());
      },
      (user) async {
        await secureStorage.saveToken(user.token);
        await secureStorage.saveUserRole(user.role.name);

        final userModel = model.UserModel(
          id: user.id,
          name: user.name,
          email: 'bio@user.com',
          role: model.UserRole.values.byName(user.role.name),
        );
        emit(Authenticated(userModel, user.token));
      },
    );
  }

  /// Perform Logout
  Future<void> logout() async {
    emit(AuthLoading());
    await secureStorage.deleteAll();
    await authRepository.logout();
    emit(Unauthenticated());
  }

  // Compatibility method for profile page flow.
  void updateProfile({
    required String name,
    required String bio,
    required String halaqoh,
  }) {}
}
