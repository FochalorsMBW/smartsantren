import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smartsantren/core/services/secure_storage_service.dart';
import 'package:smartsantren/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:smartsantren/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:smartsantren/features/auth/presentation/cubit/auth_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final Map<String, String> secureStore = {};
  const MethodChannel secureStorageChannel = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, (call) async {
          switch (call.method) {
            case 'write':
              secureStore[call.arguments['key'] as String] =
                  call.arguments['value'] as String? ?? '';
              return null;
            case 'read':
              return secureStore[call.arguments['key'] as String];
            case 'delete':
              secureStore.remove(call.arguments['key'] as String);
              return null;
            case 'deleteAll':
              secureStore.clear();
              return null;
            case 'readAll':
              return Map<String, String>.from(secureStore);
            case 'containsKey':
              return secureStore.containsKey(call.arguments['key'] as String);
            default:
              return null;
          }
        });
  });

  tearDown(() {
    secureStore.clear();
  });

  tearDownAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, null);
  });

  test(
    'mentor session stores full user and restores updated profile',
    () async {
      final secureStorage = SecureStorageService();
      final authRepository = AuthRepositoryImpl(secureStorage: secureStorage);
      final authCubit = AuthCubit(
        authRepository: authRepository,
        secureStorage: secureStorage,
      );

      await authCubit.login('mentor@smartsantren.id', 'password123');

      expect(authCubit.state, isA<Authenticated>());
      final authenticated = authCubit.state as Authenticated;
      expect(authenticated.user.email, 'demo_mentor@smartsantren.id');
      expect(authenticated.user.role.name, 'mentor');

      await authCubit.updateProfile(
        name: 'Ust. Mentor Baru',
        bio: 'Membina tahfidz angkatan inti.',
        halaqoh: 'Halaqoh Umar',
      );

      final restoredCubit = AuthCubit(
        authRepository: authRepository,
        secureStorage: secureStorage,
      );

      await restoredCubit.checkAuthStatus();

      expect(restoredCubit.state, isA<Authenticated>());
      final restored = restoredCubit.state as Authenticated;
      expect(restored.user.name, 'Ust. Mentor Baru');
      expect(restored.user.personalia['bio'], 'Membina tahfidz angkatan inti.');
      expect(restored.user.personalia['halaqoh'], 'Halaqoh Umar');

      await authCubit.close();
      await restoredCubit.close();
    },
  );

  test('auth rejects unknown email', () async {
    final secureStorage = SecureStorageService();
    final authRepository = AuthRepositoryImpl(secureStorage: secureStorage);
    final authCubit = AuthCubit(
      authRepository: authRepository,
      secureStorage: secureStorage,
    );

    await authCubit.login('unknown@smartsantren.id', 'password123');

    expect(authCubit.state, isA<Unauthenticated>());
    expect(await secureStorage.getToken(), isNull);

    await authCubit.close();
  });
}
