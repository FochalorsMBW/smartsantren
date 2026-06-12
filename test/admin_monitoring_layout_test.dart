import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smartsantren/features/admin/presentation/cubit/admin_cubit.dart';
import 'package:smartsantren/features/admin/presentation/pages/admin_mentor_slivers.dart';
import 'package:smartsantren/features/mentor/data/repositories/santri_repository_impl.dart';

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

  Future<AdminLoaded> loadAdminState(
    WidgetTester tester,
    AdminCubit cubit,
  ) async {
    cubit.fetchAdminData();
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump(const Duration(milliseconds: 260));
    await tester.pump(const Duration(milliseconds: 260));

    final state = cubit.state;
    expect(state, isA<AdminLoaded>());
    final loaded = state as AdminLoaded;
    expect(loaded.mentorDirectory.items, isNotEmpty);
    return loaded;
  }

  Future<void> pumpMonitoring(
    WidgetTester tester,
    AdminCubit cubit,
    AdminLoaded state, {
    Size size = const Size(390, 844),
    ValueChanged<String>? onMenuSelected,
  }) async {
    addTearDown(() async => binding.setSurfaceSize(null));
    await binding.setSurfaceSize(size);
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder:
                  (context) => CustomScrollView(
                    slivers: buildAdminMonitoringMentorSlivers(
                      context: context,
                      state: state,
                      isDark: true,
                      accentColor: Colors.green,
                      isDesktop: false,
                      onMenuSelected: onMenuSelected ?? (_) {},
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('monitoring layout uses neutral operational labels', (
    tester,
  ) async {
    final cubit = AdminCubit(SantriRepositoryImpl());
    addTearDown(cubit.close);
    final state = await loadAdminState(tester, cubit);

    final errors = await captureFlutterErrors(() async {
      await pumpMonitoring(tester, cubit, state);

      expect(find.text('Monitoring Binaan'), findsOneWidget);
      expect(find.text('Belum Dibina'), findsOneWidget);
      expect(find.text('Mentor Kosong'), findsOneWidget);
      expect(find.text('19'), findsWidgets);
      expect(find.text('Perlu Penyeimbangan'), findsWidgets);
      expect(find.text('Perlu Tindak Lanjut'), findsOneWidget);
      expect(find.text('Distribusi Binaan'), findsOneWidget);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -420));
      await tester.pump(const Duration(milliseconds: 180));
      expect(find.text('Kosong'), findsWidgets);

      expect(find.text('Performa Mentor'), findsNothing);
      expect(find.text('Presensi'), findsNothing);
      expect(find.text('Prestasi Binaan'), findsNothing);
    });

    expect(renderOverflowMessages(errors), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ringkasan dialog links back to binaan management', (
    tester,
  ) async {
    final cubit = AdminCubit(SantriRepositoryImpl());
    addTearDown(cubit.close);
    final state = await loadAdminState(tester, cubit);
    String? selectedMenu;

    await pumpMonitoring(
      tester,
      cubit,
      state,
      onMenuSelected: (menu) => selectedMenu = menu,
    );
    await tester.tap(find.byTooltip('Ringkasan Binaan').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    await tester.pump(const Duration(milliseconds: 360));

    expect(find.text('Ringkasan Binaan'), findsOneWidget);
    expect(find.text('Total Binaan'), findsOneWidget);
    expect(find.text('Contoh Target'), findsOneWidget);
    expect(find.text('Contoh Binaan'), findsOneWidget);

    await tester.tap(find.text('Kelola Binaan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    expect(selectedMenu, 'Santri Binaan');
  });
}
