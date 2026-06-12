import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smartsantren/features/admin/presentation/cubit/admin_cubit.dart';
import 'package:smartsantren/features/admin/presentation/widgets/admin_dashboard_sections.dart';
import 'package:smartsantren/features/mentor/data/models/santri_model.dart';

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

  SantriModel santri({
    required String id,
    required String name,
    List<TadarusLog> tadarusHistory = const [],
    List<SholatRecord> sholatRecords = const [],
  }) {
    return SantriModel(
      id: id,
      name: name,
      progressList: const [],
      history: const [],
      tadarusHistory: tadarusHistory,
      sholatRecords: sholatRecords,
      photoUrl: '',
    );
  }

  AdminLoaded testState() {
    final now = DateTime.now();
    final oldDate = now.subtract(const Duration(days: 10));
    final santris = [
      santri(
        id: 's001',
        name: 'Ahmad Lengkap',
        tadarusHistory: [TadarusLog(surahName: 'Al-Mulk', ayat: 10, date: now)],
        sholatRecords: [
          SholatRecord(
            date: now,
            isSubuh: true,
            isDzuhur: true,
            isAshar: true,
            isMaghrib: true,
            isIsya: true,
          ),
        ],
      ),
      santri(id: 's002', name: 'Bagus Belum Input'),
      santri(
        id: 's003',
        name: 'Citra Tilawah',
        tadarusHistory: [
          TadarusLog(surahName: 'Al-Baqarah', ayat: 20, date: now),
        ],
      ),
      santri(
        id: 's004',
        name: 'Dini Catatan Lama',
        sholatRecords: [
          SholatRecord(
            date: oldDate,
            isSubuh: true,
            isDzuhur: true,
            isAshar: true,
            isMaghrib: true,
            isIsya: true,
          ),
        ],
      ),
      santri(
        id: 's005',
        name: 'Eko Sholat Sebagian',
        sholatRecords: [SholatRecord(date: now, isSubuh: true)],
      ),
      santri(
        id: 's006',
        name: 'Fadli Sholat Lengkap',
        sholatRecords: [
          SholatRecord(
            date: now,
            isSubuh: true,
            isDzuhur: true,
            isAshar: true,
            isMaghrib: true,
            isIsya: true,
          ),
        ],
      ),
    ];

    return AdminLoaded(
      const [],
      santris,
      const [],
      totalSantriCount: santris.length,
    );
  }

  Future<void> pumpRekapIbadah(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    addTearDown(() async => binding.setSurfaceSize(null));
    await binding.setSurfaceSize(size);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomScrollView(
            slivers: buildAdminRekapitulasiSlivers(
              state: testState(),
              isDark: true,
              accentColor: Colors.green,
              isDesktop: false,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
  }

  testWidgets('rekap ibadah renders neutral monitoring content', (
    tester,
  ) async {
    final errors = await captureFlutterErrors(() async {
      await pumpRekapIbadah(tester);

      expect(find.text('Rekap Ibadah'), findsOneWidget);
      expect(
        find.text('Pantau keterisian catatan sholat dan tilawah santri.'),
        findsOneWidget,
      );
      expect(find.text('Catatan Terisi'), findsOneWidget);
      expect(find.text('Belum Input'), findsOneWidget);
      expect(find.text('Tilawah Aktif'), findsOneWidget);
      expect(find.text('Perlu Tindak Lanjut'), findsWidgets);
      expect(find.text('Kelengkapan Catatan 7 Hari'), findsOneWidget);
      expect(find.text('Belum ada catatan'), findsWidgets);
      expect(find.text('Catatan sholat belum lengkap'), findsWidgets);
      expect(find.text('Tilawah belum tercatat'), findsWidgets);

      expect(find.text('Analitik Eksekutif'), findsNothing);
      expect(find.text('Rating Mentor'), findsNothing);
      expect(find.textContaining('performa'), findsNothing);
    });

    expect(renderOverflowMessages(errors), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('period filter changes the visible aggregation', (tester) async {
    await pumpRekapIbadah(tester);

    expect(find.text('30 Hari'), findsOneWidget);
    await tester.tap(find.text('30 Hari'));
    await tester.pump(const Duration(milliseconds: 220));

    expect(find.text('Dini Catatan Lama'), findsWidgets);
    expect(find.text('Tilawah belum tercatat'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
