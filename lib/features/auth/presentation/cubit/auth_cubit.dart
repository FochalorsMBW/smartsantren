import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/access/access_cubit.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/models/user_model.dart' as model; // Import Model DTO
import 'auth_state.dart';
import '../../../mentor/domain/repositories/santri_repository.dart';
import '../../../mentor/data/repositories/santri_repository_impl.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository authRepository;
  final SecureStorageService secureStorage;
  final SantriRepository santriRepository;
  final AccessCubit accessCubit;

  AuthCubit({
    required this.authRepository,
    required this.secureStorage,
    SantriRepository? santriRepository,
    AccessCubit? accessCubit,
  }) : santriRepository = santriRepository ?? SantriRepositoryImpl(),
       accessCubit = accessCubit ?? AccessCubit(secureStorage),
       super(AuthInitial());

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
            final userModel = _mapDomainUser(user);
            await _persistSession(userModel, user.token);
            await Future.wait([
              santriRepository.refreshAll(),
              accessCubit.refreshFromApi(),
            ]);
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
    await result.fold<Future<void>>(
      (failure) async {
        emit(AuthError(failure.toString()));
        emit(Unauthenticated());
      },
      (user) async {
        final userModel = _mapDomainUser(user);
        await _persistSession(userModel, user.token);
        await Future.wait([
          santriRepository.refreshAll(),
          accessCubit.refreshFromApi(),
        ]);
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
        await Future.wait([
          santriRepository.refreshAll(),
          accessCubit.refreshFromApi(),
        ]);
        emit(Authenticated(userModel, user.token));
      },
    );
  }

  /// Perform Logout
  Future<void> logout() async {
    emit(AuthLoading());
    await authRepository.logout();
    await secureStorage.deleteAll();
    emit(Unauthenticated());
  }

  Future<void> expireSession() async {
    await secureStorage.deleteAll();
    emit(Unauthenticated());
  }

  Future<void> updateProfile({
    String? name,
    String? bio,
    String? halaqoh,
  }) async {
    final currentState = state;
    if (currentState is! Authenticated) return;

    final metadata = <String, String>{
      ...currentState.user.personalia,
      if (bio != null && bio.trim().isNotEmpty) 'bio': bio.trim(),
      if (halaqoh != null && halaqoh.trim().isNotEmpty)
        'halaqoh': halaqoh.trim(),
    };
    final result = await authRepository.updateProfile({
      if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      'metadata': metadata,
    });
    await result.fold<Future<void>>(
      (failure) async => emit(AuthError(failure.toString())),
      (updated) async {
        final userModel = _mapDomainUser(updated);
        await _persistSession(userModel, currentState.token);
        emit(Authenticated(userModel, currentState.token));
      },
    );
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final currentState = state;
    if (currentState is! Authenticated) return false;
    final result = await authRepository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    return result.fold<Future<bool>>((_) async => false, (_) async {
      final updated = model.UserModel(
        id: currentState.user.id,
        name: currentState.user.name,
        email: currentState.user.email,
        role: currentState.user.role,
        personalia: {
          ...currentState.user.personalia,
          'mustChangePassword': 'false',
        },
      );
      await _persistSession(updated, currentState.token);
      emit(Authenticated(updated, currentState.token));
      return true;
    });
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
