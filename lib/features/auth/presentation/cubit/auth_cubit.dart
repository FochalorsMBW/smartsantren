import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/models/user_model.dart' as model; // Import Model DTO
import 'auth_state.dart';
import 'package:smartsantren/features/mentor/data/repositories/santri_repository_impl.dart';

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

        await result.fold<Future<void>>(
          (failure) async {
            await secureStorage.deleteAll();
            emit(Unauthenticated());
          },
          (user) async {
            emit(Authenticated(_mapDomainUser(user), user.token));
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
    await result.fold<Future<void>>(
      (failure) async {
        emit(AuthError(failure.toString()));
        emit(Unauthenticated());
      },
      (user) async {
        final userModel = _mapDomainUser(user);
        await _persistSession(userModel, user.token);
        emit(Authenticated(userModel, user.token));
      },
    );
  }

  /// Perform Biometric Login Logic
  Future<void> loginWithBiometrics() async {
    emit(AuthLoading());

    final result = await authRepository.biometricLogin();
    await result.fold<Future<void>>(
      (failure) async {
        emit(AuthError(failure.toString()));
        emit(Unauthenticated());
      },
      (user) async {
        final userModel = _mapDomainUser(user);
        await _persistSession(userModel, user.token);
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

  Future<void> updateProfile({
    String? name,
    String? bio,
    String? halaqoh,
    String? password,
  }) async {
    final currentState = state;
    if (currentState is! Authenticated) return;

    final Map<String, String> newPersonalia = {
      if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      if (bio != null && bio.trim().isNotEmpty) 'bio': bio.trim(),
      if (halaqoh != null && halaqoh.trim().isNotEmpty) 'halaqoh': halaqoh.trim(),
      if (password != null && password.isNotEmpty) 'password': password,
    };

    // Update in SantriRepositoryImpl singleton
    final repo = SantriRepositoryImpl();
    repo.updateUserPersonalia(currentState.user.id, newPersonalia);

    // Get the updated user from repository to keep UI in sync
    final updatedUser = repo.users.firstWhere((u) => u.id == currentState.user.id);

    await secureStorage.saveCurrentUserJson(jsonEncode(updatedUser.toJson()));
    emit(Authenticated(updatedUser, currentState.token));
  }

  model.UserModel _mapDomainUser(User user) {
    return model.UserModel(
      id: user.id,
      name: user.name,
      email: user.email,
      role: model.UserRole.values.byName(user.role.name),
      personalia: user.personalia,
    );
  }

  Future<void> _persistSession(model.UserModel user, String token) async {
    await secureStorage.saveToken(token);
    await secureStorage.saveUserRole(user.role.name);
    await secureStorage.saveCurrentUserJson(jsonEncode(user.toJson()));
  }
}
