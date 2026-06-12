import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smartsantren/features/admin/presentation/cubit/admin_cubit.dart';
import 'package:smartsantren/features/admin/presentation/pages/santri_management_screen.dart';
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

  Future<void> pumpSantriBinaan(
    WidgetTester tester,
    AdminCubit cubit, {
    Size size = const Size(390, 844),
  }) async {
    addTearDown(() async => binding.setSurfaceSize(null));
    await binding.setSurfaceSize(size);
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: const MaterialApp(
          home: Scaffold(
            body: CustomScrollView(
              slivers: [SliverToBoxAdapter(child: SantriManagementScreen())],
            ),
          ),
        ),
      ),
    );
    cubit.fetchAdminData();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 140));
    await tester.pump(const Duration(milliseconds: 260));
  }

  Future<void> pumpUi(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 260));
  }

  testWidgets('mobile assignment layout renders without overflow', (
    tester,
  ) async {
    final cubit = AdminCubit(SantriRepositoryImpl());
    addTearDown(cubit.close);

    final errors = await captureFlutterErrors(() async {
      await pumpSantriBinaan(tester, cubit, size: const Size(320, 760));

      expect(find.text('Pembagian Binaan'), findsOneWidget);
      expect(find.text('Cari mentor atau santri...'), findsOneWidget);
      expect(find.text('Belum Dibina'), findsWidgets);
      expect(find.text('Mentor Demo'), findsOneWidget);
      expect(find.text('Ust. Ahmad Hidayat'), findsOneWidget);
      expect(find.text('Usth. Aisyah'), findsOneWidget);
    });

    expect(renderOverflowMessages(errors), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('expanded mentor card shows compact santri list', (tester) async {
    final cubit = AdminCubit(SantriRepositoryImpl());
    addTearDown(cubit.close);

    final errors = await captureFlutterErrors(() async {
      await pumpSantriBinaan(tester, cubit);
      await tester.scrollUntilVisible(
        find.text('Ust. Ahmad Hidayat'),
        260,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Ust. Ahmad Hidayat'));
      await pumpUi(tester);

      expect(find.text('Ahmad Syafiq'), findsOneWidget);
      expect(find.textContaining('S001 - Target'), findsOneWidget);
      expect(find.byIcon(Icons.swap_horiz_rounded), findsWidgets);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Hapus'), findsNothing);
    });

    expect(renderOverflowMessages(errors), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('search and filters narrow assignment groups', (tester) async {
    final cubit = AdminCubit(SantriRepositoryImpl());
    addTearDown(cubit.close);

    final errors = await captureFlutterErrors(() async {
      await pumpSantriBinaan(tester, cubit);

      await tester.enterText(find.byType(TextField).first, 'Bilal');
      await pumpUi(tester);
      expect(find.text('Ust. Bilal'), findsOneWidget);
      expect(find.text('Ust. Ahmad Hidayat'), findsNothing);

      await tester.enterText(find.byType(TextField).first, 'Citra Lestari');
      await pumpUi(tester);
      expect(find.text('Belum Ada Pembimbing'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, '');
      await pumpUi(tester);
      final kosongFilter = find.widgetWithText(FilterChip, 'Kosong');
      final belumDibinaFilter = find.widgetWithText(FilterChip, 'Belum Dibina');
      await tester.dragUntilVisible(
        kosongFilter,
        find.byType(SingleChildScrollView).at(1),
        const Offset(-80, 0),
      );
      await pumpUi(tester);
      await tester.tap(kosongFilter);
      await pumpUi(tester);
      expect(find.text('Ust. Bilal'), findsOneWidget);
      expect(find.text('Ust. Ahmad Hidayat'), findsNothing);

      await tester.dragUntilVisible(
        belumDibinaFilter,
        find.byType(SingleChildScrollView).at(1),
        const Offset(-80, 0),
      );
      await pumpUi(tester);
      await tester.tap(belumDibinaFilter);
      await pumpUi(tester);
      expect(find.text('Belum Ada Pembimbing'), findsOneWidget);
      expect(find.text('Bima Sakti'), findsOneWidget);
    });

    expect(renderOverflowMessages(errors), isEmpty);
    expect(tester.takeException(), isNull);
  });
}
