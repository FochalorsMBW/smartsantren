import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:smartsantren/core/settings/settings_cubit.dart';
import 'package:smartsantren/core/services/secure_storage_service.dart';
import 'package:smartsantren/core/theme/app_theme.dart';
import 'package:smartsantren/core/theme/theme_cubit.dart';
import 'package:smartsantren/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:smartsantren/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:smartsantren/features/profile/presentation/pages/app_preferences_page.dart';
import 'package:smartsantren/features/profile/presentation/pages/profile_settings_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final secureStore = <String, String>{};
  const secureStorageChannel = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  setUpAll(() {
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

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, null);
  });

  setUp(() {
    secureStore.clear();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Profil Saya hanya memuat identitas dan aksi akun', (
    tester,
  ) async {
    final harness = await _pumpHarness(
      tester,
      const ProfileSettingsPage(),
      authenticated: true,
    );

    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('Nama Lengkap'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Role'), findsOneWidget);
    expect(find.text('Ubah Password'), findsOneWidget);
    expect(find.text('📚'), findsNothing);
    expect(find.text('🛡️'), findsNothing);
    expect(find.text('🕌'), findsNothing);
    expect(find.text('Keluar dari Aplikasi'), findsNothing);
    expect(find.text('Tema Aplikasi'), findsNothing);
    expect(find.text('Ukuran Font'), findsNothing);
    expect(find.text('Warna Aksen'), findsNothing);
    expect(find.text('Notifikasi Aktivitas'), findsNothing);
    expect(find.text('Login Biometrik'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('SmartSantren'),
      260,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();

    final currentYear = DateTime.now().year;
    expect(find.text('SmartSantren'), findsOneWidget);
    expect(find.text('SmartSantren Admin Dashboard'), findsNothing);
    expect(find.text('Version 2.0.0'), findsOneWidget);
    expect(
      find.text('\u00A9 $currentYear SmartSantren - All Rights Reserved'),
      findsOneWidget,
    );

    await harness.dispose();
  });

  testWidgets('Preferensi Aplikasi memakai SettingsCubit dan ThemeCubit', (
    tester,
  ) async {
    final harness = await _pumpHarness(
      tester,
      const AppPreferencesPage(),
      authenticated: false,
    );

    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Preferensi Aplikasi'), findsOneWidget);
    expect(find.text('Notifikasi Aktivitas'), findsOneWidget);
    expect(find.text('Login Biometrik'), findsOneWidget);
    expect(find.text('Segera hadir'), findsOneWidget);

    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    expect(harness.settingsCubit.state.notificationsEnabled, isFalse);

    await tester.tap(find.text('Gelap'));
    await tester.pump();
    expect(harness.themeCubit.state.mode, ThemeMode.dark);

    await tester.tap(find.text('Ocean'));
    await tester.pump();
    expect(harness.themeCubit.state.accentColor, const Color(0xFF0D47A1));

    await harness.dispose();
  });

  testWidgets(
    'Preferensi bantuan tersedia dan tentang aplikasi tetap ringkas',
    (tester) async {
      final harness = await _pumpHarness(
        tester,
        const AppPreferencesPage(),
        authenticated: false,
      );

      await tester.pump(const Duration(milliseconds: 300));

      await tester.scrollUntilVisible(
        find.text('Pusat Bantuan'),
        260,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Pusat Bantuan'));
      await tester.pumpAndSettle();

      expect(find.text('Pusat Bantuan'), findsOneWidget);
      expect(
        find.text('Akun santri dibuat dan dikelola oleh admin atau mentor.'),
        findsOneWidget,
      );

      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('TENTANG APLIKASI'),
        360,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('SmartSantren'), findsOneWidget);
      expect(find.text('Versi 2.1.5'), findsOneWidget);
      expect(find.text('Dibuat untuk modernisasi pesantren'), findsNothing);
      expect(find.textContaining('Terbaru:'), findsNothing);
      expect(find.text('Lihat Changelog Penuh'), findsNothing);

      await harness.dispose();
    },
  );
}

Future<_Harness> _pumpHarness(
  WidgetTester tester,
  Widget child, {
  required bool authenticated,
}) async {
  final secureStorage = SecureStorageService();
  final authCubit = AuthCubit(
    authRepository: AuthRepositoryImpl(secureStorage: secureStorage),
    secureStorage: secureStorage,
  );
  final themeCubit = ThemeCubit();
  final settingsCubit = SettingsCubit();

  await themeCubit.loadSavedTheme();
  await settingsCubit.loadSettings();
  if (authenticated) {
    await authCubit.login('admin@smartsantren.com', 'admin123');
  }

  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: authCubit),
        BlocProvider.value(value: themeCubit),
        BlocProvider.value(value: settingsCubit),
      ],
      child: MaterialApp(
        theme: AppTheme.light(AppTheme.deepGreen),
        darkTheme: AppTheme.dark(AppTheme.deepGreen),
        home: child,
      ),
    ),
  );

  return _Harness(
    authCubit: authCubit,
    themeCubit: themeCubit,
    settingsCubit: settingsCubit,
  );
}

class _Harness {
  _Harness({
    required this.authCubit,
    required this.themeCubit,
    required this.settingsCubit,
  });

  final AuthCubit authCubit;
  final ThemeCubit themeCubit;
  final SettingsCubit settingsCubit;

  Future<void> dispose() async {
    await authCubit.close();
    await themeCubit.close();
    await settingsCubit.close();
  }
}
