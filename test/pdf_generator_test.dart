import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartsantren/core/utils/pdf_generator.dart';
import 'package:smartsantren/features/mentor/data/models/santri_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  SantriModel sampleSantri() {
    final date = DateTime(2026, 6, 12);
    return SantriModel(
      id: 'S001',
      name: 'Irfan Hakim',
      progressList: [SurahProgress(surahName: 'Al-Mulk', completedAyahs: 15)],
      history: [
        SetoranLog(
          surahName: 'Al-Mulk',
          startAyat: 1,
          endAyat: 15,
          date: date,
          mentorName: 'Mentor Demo',
        ),
      ],
      tadarusHistory: [
        TadarusLog(surahName: 'Al-Baqarah', ayat: 20, date: date),
      ],
      sholatRecords: [
        SholatRecord(
          date: date,
          isSubuh: true,
          isDzuhur: true,
          isAshar: true,
          isMaghrib: true,
          isIsya: true,
        ),
      ],
      photoUrl: '',
      mentorId: 'M888',
      personalia: const {'gender': 'L'},
    );
  }

  test(
    'admin report builder creates a valid PDF using pondok identity',
    () async {
      final bytes = await PdfGenerator.buildAdminReportBytes(
        santris: [sampleSantri()],
        mentors: const ['Mentor Demo'],
        pondokName: 'Pondok QA SmartSantren',
        pondokAddress: 'Jl. QA No. 1',
        pondokContact: '0812-0000-0000',
        generatedAt: DateTime(2026, 6, 12, 8),
        loadLogo: false,
      );

      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      expect(bytes.length, greaterThan(1500));
    },
  );

  test('mentor report builder creates a valid bimbingan PDF', () async {
    final bytes = await PdfGenerator.buildMentorReportBytes(
      santris: [sampleSantri()],
      pondokName: 'SmartSantren',
      generatedAt: DateTime(2026, 6, 12, 8),
      loadLogo: false,
    );

    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(bytes.length, greaterThan(1500));
  });

  test('report identity normalization handles empty placeholder values', () {
    expect(
      PdfGenerator.cleanReportValueForTest(
        ' Belum diisi ',
        fallback: 'SmartSantren',
      ),
      'SmartSantren',
    );
    expect(
      PdfGenerator.cleanReportValueForTest(
        ' Pondok Minang ',
        fallback: 'SmartSantren',
      ),
      'Pondok Minang',
    );
  });

  test('report font assets are bundled for offline PDF generation', () async {
    final regular = await rootBundle.load('assets/fonts/roboto-regular.ttf');
    final bold = await rootBundle.load('assets/fonts/roboto-bold.ttf');
    final italic = await rootBundle.load('assets/fonts/roboto-italic.ttf');

    expect(regular.lengthInBytes, greaterThan(100000));
    expect(bold.lengthInBytes, greaterThan(100000));
    expect(italic.lengthInBytes, greaterThan(100000));
  });

  test('pdf generator source keeps V1 report terminology aligned', () {
    final source = File('lib/core/utils/pdf_generator.dart').readAsStringSync();

    expect(source, contains('assets/branding/smartsantren-logo-mark.png'));
    expect(source, contains('Laporan Admin SmartSantren'));
    expect(source, contains('Laporan Bimbingan Mentor'));
    expect(source, contains('Setoran 7 Hari'));
    expect(source, contains('Tilawah 7 Hari'));
    expect(source, contains('Sholat 7 Hari'));
    expect(source, isNot(contains('Keterisian Tilawah (%)')));
    expect(source, isNot(contains('Keterisian Sholat (%)')));
    expect(source, isNot(contains("pw.Text('SMARTSANTREN'")));
    expect(source, isNot(contains('Keterisian Tadarus')));
    expect(source, isNot(contains('Placeholder')));
  });
}
