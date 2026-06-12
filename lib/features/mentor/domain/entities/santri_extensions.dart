import 'package:flutter/material.dart';
import '../../data/models/santri_model.dart';
import '../../../../core/utils/quran_data.dart';
import '../../../auth/data/models/user_model.dart';

class SholatChecklistItem {
  final String label;
  final String subtitle;
  final IconData icon;
  final bool done;

  const SholatChecklistItem({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.done,
  });
}

/// Extension for SetoranLog to handle derived logic and display text
extension SetoranLogX on SetoranLog {
  int get ayat => endAyat;

  String get grade {
    if (assessment.isEmpty) return '-';
    final avg = (assessment.values.reduce((a, b) => a + b) / assessment.length);
    if (avg >= 90) return 'A';
    if (avg >= 80) return 'B';
    if (avg >= 70) return 'C';
    return 'D';
  }
}

/// Extension for SurahProgress to handle progress calculations
extension SurahProgressX on SurahProgress {
  double get progress {
    final surah = QuranData.getSurahByName(surahName);
    if (surah == null || surah.numberOfAyahs == 0) return 0.0;
    return completedAyahs / surah.numberOfAyahs;
  }

  bool get isCompleted => progress >= 1.0;

  String get formattedProgress {
    final surah = QuranData.getSurahByName(surahName);
    if (surah == null) return '$completedAyahs ayat';
    return '$completedAyahs / ${surah.numberOfAyahs} ayat';
  }
}

extension SholatRecordX on SholatRecord {
  bool get isSunnahTracking => trackingType == SholatRecord.trackingTypeSunnah;

  bool occursOn(DateTime other) {
    return date.year == other.year &&
        date.month == other.month &&
        date.day == other.day;
  }

  List<SholatChecklistItem> get checklistItems {
    if (isSunnahTracking) {
      return [
        SholatChecklistItem(
          label: 'Dhuha',
          subtitle: 'Min. 2 rakaat waktu pagi',
          icon: Icons.wb_sunny,
          done: isDhuha,
        ),
        SholatChecklistItem(
          label: 'Tahajjud',
          subtitle: 'Min. 2 rakaat sepertiga malam',
          icon: Icons.nights_stay,
          done: isTahajjud,
        ),
        SholatChecklistItem(
          label: 'Witir',
          subtitle: 'Ganjil sebagai penutup malam',
          icon: Icons.bedtime,
          done: isWitir,
        ),
        SholatChecklistItem(
          label: 'Rawatib',
          subtitle: "Qabliyah dan ba'diyah",
          icon: Icons.sync,
          done: isRawatib,
        ),
      ];
    }

    return [
      SholatChecklistItem(
        label: 'Subuh',
        subtitle: '2 rakaat',
        icon: Icons.nights_stay,
        done: isSubuh,
      ),
      SholatChecklistItem(
        label: 'Dzuhur',
        subtitle: '4 rakaat',
        icon: Icons.wb_sunny,
        done: isDzuhur,
      ),
      SholatChecklistItem(
        label: 'Ashar',
        subtitle: '4 rakaat',
        icon: Icons.cloud,
        done: isAshar,
      ),
      SholatChecklistItem(
        label: 'Maghrib',
        subtitle: '3 rakaat',
        icon: Icons.wb_twilight,
        done: isMaghrib,
      ),
      SholatChecklistItem(
        label: 'Isya',
        subtitle: '4 rakaat',
        icon: Icons.nightlight_round,
        done: isIsya,
      ),
    ];
  }

  int get completedCount => checklistItems.where((item) => item.done).length;

  int get trackedCount => checklistItems.length;

  String get trackingLabel =>
      isSunnahTracking ? 'Sholat Sunnah' : 'Sholat Wajib';
}

/// Extension for SantriModel to handle complex derived logic and UI display logic
extension SantriModelX on SantriModel {
  /// Overall progress average for all targets
  double get cumulativeProgress {
    if (progressList.isEmpty) return 0.0;
    double total = 0;
    for (var p in progressList) {
      total += p.progress;
    }
    return total / progressList.length;
  }

  /// Current active target surah name
  String get activeTarget {
    if (progressList.isEmpty) return 'Belum ada target';
    final active = progressList.firstWhere(
      (p) => !p.isCompleted,
      orElse: () => progressList.last,
    );
    return active.surahName;
  }

  /// Tilawah progress logic. Field tetap tadarusHistory untuk kompatibilitas.
  double get tadarusProgress {
    if (tadarusHistory.isEmpty) return 0.0;

    double furthestProgress = 0.0;
    for (var log in tadarusHistory) {
      final surah = QuranData.getSurahByName(log.surahName);
      if (surah != null && surah.number >= 2) {
        final boundedAyat = log.ayat.clamp(0, surah.numberOfAyahs);
        final completedFraction =
            surah.numberOfAyahs == 0 ? 0.0 : boundedAyat / surah.numberOfAyahs;
        final progressMarker = (surah.number - 2) + completedFraction;
        if (progressMarker > furthestProgress) {
          furthestProgress = progressMarker;
        }
      }
    }
    return (furthestProgress / 113.0).clamp(0.0, 1.0);
  }

  bool get isTadarusKhatam => tadarusProgress >= 1.0;

  int get tadarusStreakDays {
    if (tadarusHistory.isEmpty) return 0;

    final uniqueDays =
        tadarusHistory
            .map((log) => DateTime(log.date.year, log.date.month, log.date.day))
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));

    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    if (uniqueDays.first != todayOnly) return 0;

    int streak = 1;
    var expected = todayOnly.subtract(const Duration(days: 1));

    for (final day in uniqueDays.skip(1)) {
      if (day == expected) {
        streak++;
        expected = expected.subtract(const Duration(days: 1));
        continue;
      }

      if (day.isBefore(expected)) {
        break;
      }
    }

    return streak;
  }

  /// Sholat module progress logic
  double get sholatProgress {
    if (sholatRecords.isEmpty) return 0.0;

    final totalTracked = totalSholatTracked;
    if (totalTracked == 0) return 0.0;
    return (totalSholatCompleted / totalTracked).clamp(0.0, 1.0);
  }

  int get totalSholatCompleted =>
      sholatRecords.fold<int>(0, (sum, record) => sum + record.completedCount);

  int get totalSholatTracked =>
      sholatRecords.fold<int>(0, (sum, record) => sum + record.trackedCount);

  SholatRecord? sholatRecordForDate(
    DateTime date, {
    String trackingType = SholatRecord.trackingTypeSunnah,
  }) {
    final matches =
        sholatRecords
            .where(
              (record) =>
                  record.trackingType == trackingType && record.occursOn(date),
            )
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));

    if (matches.isEmpty) return null;
    return matches.first;
  }

  SholatRecord? get todaySunnahRecord => sholatRecordForDate(DateTime.now());

  SholatRecord? get latestSunnahRecord {
    final matches =
        sholatRecords.where((record) => record.isSunnahTracking).toList()
          ..sort((a, b) => b.date.compareTo(a.date));

    if (matches.isEmpty) return null;
    return matches.first;
  }

  /// --- UI Display Logic (Prinsip 10.4 & 11) ---

  String getMentorLabel(UserModel? currentMentor) {
    if (currentMentor != null) {
      return 'Dibina oleh ${currentMentor.name}';
    }
    return 'Belum ada pembimbing';
  }

  Color getStatusColor(UserModel? currentMentor) {
    return currentMentor != null ? Colors.grey : Colors.orange;
  }

  FontWeight? getStatusWeight(UserModel? currentMentor) {
    return currentMentor != null ? null : FontWeight.w600;
  }
}
