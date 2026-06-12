import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smartsantren/core/access/access_cubit.dart';
import 'package:smartsantren/core/services/secure_storage_service.dart';
import 'package:smartsantren/features/admin/presentation/pages/access_management_page.dart';
import 'package:smartsantren/features/admin/presentation/pages/admin_sistem_slivers.dart';
import 'package:smartsantren/features/notifications/presentation/cubit/notification_cubit.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  Future<List<FlutterErrorDetails>> captureFlutterErrors(
    Future<void> Function() body,
  ) async {
    final errors = <FlutterErrorDetails>[];
    final originalOnError = FlutterError.onError;
    FlutterError.onError = errors.add;
    try {
      await body();
    } finally {
      FlutterError.onError = originalOnError;
    }
    return errors;
  }

  List<String> renderOverflowMessages(List<FlutterErrorDetails> errors) {
    return errors
        .where(
          (error) =>
              error.exceptionAsString().contains('RenderFlex overflowed'),
        )
        .map((error) => error.toString())
        .toList();
  }

  testWidgets('Admin hierarchy slivers do not overflow on 320px mobile', (
    tester,
  ) async {
    addTearDown(() async => binding.setSurfaceSize(null));
    final errors = await captureFlutterErrors(() async {
      await binding.setSurfaceSize(const Size(320, 760));
      final accessCubit = AccessCubit(SecureStorageService());
      addTearDown(accessCubit.close);

      await tester.pumpWidget(
        BlocProvider.value(
          value: accessCubit,
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder:
                    (context) => CustomScrollView(
                      slivers: buildAdminHierarkiSlivers(
                        context: context,
                        isDark: false,
                        accentColor: const Color(0xFF1B5E20),
                        isDesktop: false,
                        onMenuSelected: (_) {},
                      ),
                    ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(
        find.textContaining('akses aplikasi langsung diarsipkan'),
        findsOneWidget,
      );
      expect(
        find.text('Akses personal, setoran, dan riwayat ibadah'),
        findsNothing,
      );
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -620));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -620));
      await tester.pumpAndSettle();
    });

    expect(renderOverflowMessages(errors), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Admin hierarchy slivers do not overflow on 360px mobile', (
    tester,
  ) async {
    addTearDown(() async => binding.setSurfaceSize(null));
    final errors = await captureFlutterErrors(() async {
      await binding.setSurfaceSize(const Size(360, 800));
      final accessCubit = AccessCubit(SecureStorageService());
      addTearDown(accessCubit.close);

      await tester.pumpWidget(
        BlocProvider.value(
          value: accessCubit,
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder:
                    (context) => CustomScrollView(
                      slivers: buildAdminHierarkiSlivers(
                        context: context,
                        isDark: false,
                        accentColor: const Color(0xFF1B5E20),
                        isDesktop: false,
                        onMenuSelected: (_) {},
                      ),
                    ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -620));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -620));
      await tester.pumpAndSettle();
    });

    expect(renderOverflowMessages(errors), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Standalone access management page does not overflow on mobile', (
    tester,
  ) async {
    addTearDown(() async => binding.setSurfaceSize(null));
    final errors = await captureFlutterErrors(() async {
      await binding.setSurfaceSize(const Size(320, 760));
      await tester.pumpWidget(const MaterialApp(home: AccessManagementPage()));
      await tester.pump();
      expect(
        find.text('Akses personal, setoran, dan riwayat ibadah'),
        findsNothing,
      );
      expect(
        find.textContaining('akses aplikasi langsung diarsipkan'),
        findsOneWidget,
      );
      expect(find.byType(Switch), findsNothing);
      expect(find.text('Tersedia'), findsWidgets);
      expect(find.text('Segera hadir'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -620));
      await tester.pumpAndSettle();
    });

    expect(renderOverflowMessages(errors), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Admin system settings exposes local activity log honestly', (
    tester,
  ) async {
    addTearDown(() async => binding.setSurfaceSize(null));
    final errors = await captureFlutterErrors(() async {
      await binding.setSurfaceSize(const Size(390, 844));
      final accessCubit = AccessCubit(SecureStorageService());
      final notificationCubit = NotificationCubit();
      addTearDown(accessCubit.close);
      addTearDown(notificationCubit.close);

      final pondokName = ValueNotifier<String>('SmartSantren');
      final pondokAddress = ValueNotifier<String>('Belum diisi');
      final pondokContact = ValueNotifier<String>('Belum diisi');
      addTearDown(pondokName.dispose);
      addTearDown(pondokAddress.dispose);
      addTearDown(pondokContact.dispose);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: accessCubit),
            BlocProvider.value(value: notificationCubit),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder:
                    (context) => CustomScrollView(
                      slivers: buildAdminSettingsSlivers(
                        context: context,
                        isDark: false,
                        accentColor: const Color(0xFF1B5E20),
                        isDesktop: false,
                        pondokName: pondokName,
                        pondokAddress: pondokAddress,
                        pondokContact: pondokContact,
                        onMenuSelected: (_) {},
                      ),
                    ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Identitas Pondok'), findsOneWidget);
      expect(find.text('Profil Pondok'), findsNothing);
      expect(find.text('Reset Password Mentor'), findsOneWidget);
      expect(find.text('Reset Password Pengguna'), findsNothing);
      expect(find.text('Log Aktivitas Lokal'), findsOneWidget);
      expect(find.textContaining('inbox aktivitas'), findsOneWidget);
      await tester.tap(find.text('Log Aktivitas Lokal'));
      await tester.pumpAndSettle();
      expect(find.text('Riwayat Aktivitas'), findsOneWidget);
    });

    expect(renderOverflowMessages(errors), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Admin system settings classifies archived and future modules', (
    tester,
  ) async {
    addTearDown(() async => binding.setSurfaceSize(null));
    final errors = await captureFlutterErrors(() async {
      await binding.setSurfaceSize(const Size(390, 844));
      final accessCubit = AccessCubit(SecureStorageService());
      final notificationCubit = NotificationCubit();
      addTearDown(accessCubit.close);
      addTearDown(notificationCubit.close);

      final pondokName = ValueNotifier<String>('SmartSantren');
      final pondokAddress = ValueNotifier<String>('Belum diisi');
      final pondokContact = ValueNotifier<String>('Belum diisi');
      addTearDown(pondokName.dispose);
      addTearDown(pondokAddress.dispose);
      addTearDown(pondokContact.dispose);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: accessCubit),
            BlocProvider.value(value: notificationCubit),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder:
                    (context) => CustomScrollView(
                      slivers: buildAdminSettingsSlivers(
                        context: context,
                        isDark: false,
                        accentColor: const Color(0xFF1B5E20),
                        isDesktop: false,
                        pondokName: pondokName,
                        pondokAddress: pondokAddress,
                        pondokContact: pondokContact,
                        onMenuSelected: (_) {},
                      ),
                    ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.scrollUntilVisible(
        find.text('Scope V1'),
        520,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('Scope V1'), findsOneWidget);
      expect(find.text('Akses Santri Langsung'), findsOneWidget);
      expect(find.text('Registrasi Publik Santri'), findsOneWidget);
      expect(find.text('Backup Cloud'), findsOneWidget);
      expect(find.text('Diarsipkan'), findsWidgets);
      expect(find.text('Disembunyikan'), findsOneWidget);
    });

    expect(renderOverflowMessages(errors), isEmpty);
    expect(tester.takeException(), isNull);
  });
}
