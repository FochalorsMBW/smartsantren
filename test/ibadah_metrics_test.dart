import 'package:flutter_test/flutter_test.dart';

import 'package:smartsantren/features/auth/data/models/user_model.dart';
import 'package:smartsantren/features/mentor/data/models/santri_model.dart';
import 'package:smartsantren/features/mentor/data/repositories/santri_repository_impl.dart';
import 'package:smartsantren/features/mentor/domain/entities/santri_extensions.dart';

void main() {
  test('same-day sunnah reports replace the previous record', () {
    final repository = SantriRepositoryImpl();
    const santriId = 'santri_test_ibadah_metrics';

    if (repository.getSantriById(santriId) == null) {
      repository.addUser(
        UserModel(
          id: santriId,
          name: 'Santri Test Ibadah',
          email: 'ibadah-test@smartsantren.id',
          role: UserRole.santri,
        ),
      );
    }

    final firstReportTime = DateTime(2026, 4, 23, 6, 0);
    final updatedReportTime = DateTime(2026, 4, 23, 20, 0);

    repository.addSholatRecord(
      santriId,
      SholatRecord.sunnah(date: firstReportTime, isDhuha: true),
    );
    repository.addSholatRecord(
      santriId,
      SholatRecord.sunnah(
        date: updatedReportTime,
        isDhuha: true,
        isWitir: true,
        isRawatib: true,
      ),
    );

    final santri = repository.getSantriById(santriId)!;
    final sameDayReports =
        santri.sholatRecords
            .where(
              (record) =>
                  record.trackingType == SholatRecord.trackingTypeSunnah &&
                  record.occursOn(firstReportTime),
            )
            .toList();

    expect(sameDayReports, hasLength(1));
    expect(sameDayReports.single.completedCount, 3);
    expect(sameDayReports.single.trackedCount, 4);
    expect(santri.totalSholatCompleted, 3);
    expect(santri.totalSholatTracked, 4);
    expect(santri.sholatProgress, 0.75);
  });

  test('tilawah progress counts ayat fraction and active streak', () {
    final now = DateTime.now();
    final santri = SantriModel(
      id: 'santri_tilawah_metrics',
      name: 'Santri Tilawah',
      progressList: [],
      history: [],
      tadarusHistory: [
        TadarusLog(surahName: 'Al-Baqarah', ayat: 143, date: now),
        TadarusLog(
          surahName: 'Al-Baqarah',
          ayat: 120,
          date: now.subtract(const Duration(days: 1)),
        ),
        TadarusLog(
          surahName: 'Al-Baqarah',
          ayat: 60,
          date: now.subtract(const Duration(days: 2)),
        ),
      ],
      photoUrl: '',
    );

    expect(santri.tadarusStreakDays, 3);
    expect(santri.tadarusProgress, closeTo((143 / 286) / 113, 0.000001));
  });
}
