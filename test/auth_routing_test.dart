import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:smartsantren/core/services/secure_storage_service.dart';
import 'package:smartsantren/core/theme/theme_cubit.dart';
import 'package:smartsantren/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:smartsantren/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:smartsantren/features/admin/presentation/pages/admin_dashboard_page.dart';
import 'package:smartsantren/features/mentor/presentation/pages/mentor_dashboard_page.dart';
import 'package:smartsantren/features/santri/presentation/pages/santri_dashboard_page.dart';
import 'package:smartsantren/features/admin/presentation/cubit/admin_cubit.dart';
import 'package:smartsantren/features/mentor/data/repositories/santri_repository_impl.dart';
import 'package:smartsantren/features/santri/presentation/cubit/santri_cubit.dart';
import 'package:smartsantren/features/notifications/presentation/cubit/notification_cubit.dart';
import 'package:smartsantren/main.dart' show SmartSantrenApp;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final Map<String, String> secureStore = {};
  const MethodChannel secureStorageChannel =
      MethodChannel('plugins.it_nomads.com/flutter_secure_storage');

  final originalHttpOverrides = HttpOverrides.current;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});

    HttpOverrides.global = _TestHttpOverrides();

    secureStorageChannel.setMockMethodCallHandler((call) async {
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
    secureStorageChannel.setMockMethodCallHandler(null);
    HttpOverrides.global = originalHttpOverrides;
  });

  Future<void> pumpApp(WidgetTester tester, AuthCubit authCubit) async {
    final themeCubit = ThemeCubit();

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: authCubit),
          BlocProvider.value(value: themeCubit),
          BlocProvider(
            create: (_) => AdminCubit(SantriRepositoryImpl())..fetchAdminData(),
          ),
          BlocProvider(create: (_) => SantriCubit()..loadSantri()),
          BlocProvider(create: (_) => NotificationCubit()..loadNotifications()),
        ],
        child: const SmartSantrenApp(),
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
    await authCubit.close();
  });

  testWidgets('Routes to Santri dashboard after santri login', (tester) async {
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

    expect(find.byType(SantriDashboardPage), findsOneWidget);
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
    return Stream<List<int>>.fromIterable(<List<int>>[_transparentImage]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}


