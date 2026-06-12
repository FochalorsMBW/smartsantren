import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:smartsantren/core/access/access_cubit.dart';
import 'package:smartsantren/core/settings/settings_cubit.dart';
import 'package:smartsantren/core/services/secure_storage_service.dart';
import 'package:smartsantren/core/theme/theme_cubit.dart';
import 'package:smartsantren/core/widgets/solarium_background.dart';
import 'package:smartsantren/core/widgets/solarium_floating_bottom_nav.dart';
import 'package:smartsantren/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:smartsantren/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:smartsantren/features/admin/presentation/pages/admin_dashboard_page.dart';
import 'package:smartsantren/features/mentor/presentation/pages/mentor_dashboard_page.dart';
import 'package:smartsantren/features/santri/presentation/pages/santri_access_archived_page.dart';
import 'package:smartsantren/features/santri/presentation/pages/santri_dashboard_page.dart';
import 'package:smartsantren/features/admin/presentation/cubit/admin_cubit.dart';
import 'package:smartsantren/features/mentor/data/repositories/santri_repository_impl.dart';
import 'package:smartsantren/features/mentor/domain/repositories/santri_repository.dart';
import 'package:smartsantren/features/notifications/presentation/widgets/notification_button.dart';
import 'package:smartsantren/features/santri/presentation/cubit/santri_cubit.dart';
import 'package:smartsantren/features/notifications/presentation/cubit/notification_cubit.dart';
import 'package:smartsantren/main.dart' show SmartSantrenApp;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final Map<String, String> secureStore = {};
  const MethodChannel secureStorageChannel = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  final originalHttpOverrides = HttpOverrides.current;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});

    HttpOverrides.global = _TestHttpOverrides();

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

  tearDownAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, null);
    HttpOverrides.global = originalHttpOverrides;
  });

  Future<void> pumpApp(WidgetTester tester, AuthCubit authCubit) async {
    final themeCubit = ThemeCubit();
    final settingsCubit = SettingsCubit();
    final SantriRepository santriRepository = SantriRepositoryImpl();
    final accessCubit = AccessCubit(SecureStorageService());

    await settingsCubit.loadSettings();
    await accessCubit.init();

    await tester.pumpWidget(
      ListenableProvider<SantriRepository>.value(
        value: santriRepository,
        child: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: authCubit),
            BlocProvider.value(value: themeCubit),
            BlocProvider.value(value: settingsCubit),
            BlocProvider(
              create: (_) => AdminCubit(santriRepository)..fetchAdminData(),
            ),
            BlocProvider(
              create:
                  (_) => SantriCubit(
                    repository: santriRepository,
                    authCubit: authCubit,
                  ),
            ),
            BlocProvider(
              create: (_) => NotificationCubit()..loadNotifications(),
            ),
            BlocProvider.value(value: accessCubit),
          ],
          child: const SmartSantrenApp(),
        ),
      ),
    );
  }

  testWidgets('Routes to Admin dashboard after admin login', (tester) async {
    final secureStorage = SecureStorageService();
    final authRepository = AuthRepositoryImpl(secureStorage: secureStorage);
    final authCubit = AuthCubit(
      authRepository: authRepository,
      secureStorage: secureStorage,
    );

    await pumpApp(tester, authCubit);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await authCubit.login('admin@smartsantren.com', 'admin123');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(AdminDashboardPage), findsOneWidget);
    expect(find.byType(SolariumBackground), findsWidgets);
    expect(find.byType(SolariumCurvedBottomNav), findsOneWidget);
    expect(find.byType(CurvedNavigationBar), findsOneWidget);
    expect(find.byTooltip('Dashboard'), findsWidgets);
    expect(find.text('Dashboard'), findsWidgets);
    expect(find.byType(NotificationButton), findsOneWidget);
    expect(find.text('ON'), findsNothing);
    expect(find.text('Sistem'), findsWidgets);
    expect(find.text('Aktif'), findsWidgets);
    expect(find.byTooltip('Tambah'), findsNothing);
    expect(find.textContaining('5 santri baru'), findsNothing);
    expect(
      find.textContaining('2 santri belum memiliki pembimbing'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Santri').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byTooltip('Tambah'), findsOneWidget);

    await tester.tap(find.byTooltip('Mentor').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byTooltip('Tambah'), findsOneWidget);

    await tester.tap(find.byTooltip('Sistem').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byTooltip('Tambah'), findsNothing);

    await tester.tap(find.byTooltip('Dashboard').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byTooltip('Tambah'), findsNothing);
    await authCubit.close();
  });

  testWidgets('Routes to Mentor dashboard after mentor login', (tester) async {
    final secureStorage = SecureStorageService();
    final authRepository = AuthRepositoryImpl(secureStorage: secureStorage);
    final authCubit = AuthCubit(
      authRepository: authRepository,
      secureStorage: secureStorage,
    );

    await pumpApp(tester, authCubit);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await authCubit.login('mentor@smartsantren.com', 'mentor123');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(MentorDashboardPage), findsOneWidget);
    expect(find.byType(SolariumBackground), findsWidgets);
    expect(find.byType(SolariumCurvedBottomNav), findsOneWidget);
    expect(find.byType(CurvedNavigationBar), findsOneWidget);
    expect(find.byTooltip('Bimbingan'), findsOneWidget);
    expect(find.byType(NotificationButton), findsOneWidget);
    await authCubit.close();
  });

  testWidgets('Routes to archived Santri access after santri login', (
    tester,
  ) async {
    final secureStorage = SecureStorageService();
    final authRepository = AuthRepositoryImpl(secureStorage: secureStorage);
    final authCubit = AuthCubit(
      authRepository: authRepository,
      secureStorage: secureStorage,
    );

    await pumpApp(tester, authCubit);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await authCubit.login('santri@smartsantren.com', 'santri123');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(SantriAccessArchivedPage), findsOneWidget);
    expect(find.byType(SantriDashboardPage), findsNothing);
    expect(find.byType(SolariumBackground), findsWidgets);
    expect(find.byType(SolariumCurvedBottomNav), findsNothing);
    expect(find.byType(CurvedNavigationBar), findsNothing);
    expect(find.text('Akses Santri Diarsipkan'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);
    await authCubit.close();
  });

  testWidgets('Login quick access hides Santri demo option', (tester) async {
    secureStore.clear();
    final secureStorage = SecureStorageService();
    final authRepository = AuthRepositoryImpl(secureStorage: secureStorage);
    final authCubit = AuthCubit(
      authRepository: authRepository,
      secureStorage: secureStorage,
    );

    await pumpApp(tester, authCubit);
    await authCubit.checkAuthStatus();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1600));

    expect(find.text('Admin'), findsOneWidget);
    expect(find.text('Mentor'), findsOneWidget);
    expect(find.text('Santri'), findsNothing);
    expect(
      find.text('Mode santri diarsipkan mengikuti kebijakan zero gadget.'),
      findsOneWidget,
    );
    expect(find.text('Daftar di sini'), findsNothing);
    expect(
      find.text('Akun santri dibuat oleh admin atau mentor.'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Lupa Password?'));
    await tester.pump();
    await tester.tap(find.text('Lupa Password?'));
    await tester.pump();
    expect(
      find.text(
        'Reset password dikelola admin pondok. Hubungi administrator untuk bantuan akses.',
      ),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 3));
    await authCubit.close();
  });
}

class _TestHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return _TestHttpClient();
  }
}

class _TestHttpClient implements HttpClient {
  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _TestHttpClientRequest();

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async =>
      _TestHttpClientRequest();

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TestHttpClientRequest implements HttpClientRequest {
  @override
  Future<HttpClientResponse> close() async => _TestHttpClientResponse();

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TestHttpClientResponse extends Stream<List<int>>
    implements HttpClientResponse {
  static final List<int> _transparentImage = <int>[
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
    0x00,
    0x00,
    0x00,
    0x0D,
    0x49,
    0x48,
    0x44,
    0x52,
    0x00,
    0x00,
    0x00,
    0x01,
    0x00,
    0x00,
    0x00,
    0x01,
    0x08,
    0x06,
    0x00,
    0x00,
    0x00,
    0x1F,
    0x15,
    0xC4,
    0x89,
    0x00,
    0x00,
    0x00,
    0x0A,
    0x49,
    0x44,
    0x41,
    0x54,
    0x78,
    0x9C,
    0x63,
    0x00,
    0x01,
    0x00,
    0x00,
    0x05,
    0x00,
    0x01,
    0x0D,
    0x0A,
    0x2D,
    0xB4,
    0x00,
    0x00,
    0x00,
    0x00,
    0x49,
    0x45,
    0x4E,
    0x44,
    0xAE,
    0x42,
    0x60,
    0x82,
  ];

  @override
  int get statusCode => HttpStatus.ok;

  @override
  int get contentLength => _transparentImage.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.fromIterable(<List<int>>[
      _transparentImage,
    ]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
