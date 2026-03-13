import 'package:flutter/material.dart';
import '../../data/models/santri_model.dart';
import '../../../../core/utils/quran_data.dart';
import '../../../auth/data/models/user_model.dart';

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

  /// Tadarus module progress logic
  double get tadarusProgress {
    if (tadarusHistory.isEmpty) return 0.0;

    int maxSurahSequence = 0;
    for (var log in tadarusHistory) {
      final surah = QuranData.getSurahByName(log.surahName);
      if (surah != null && surah.number >= 2) {
        int sequence = surah.number - 1;
        if (sequence > maxSurahSequence) {
          maxSurahSequence = sequence;
        }
      }
    }
    return (maxSurahSequence / 113.0).clamp(0.0, 1.0);
  }

  bool get isTadarusKhatam => tadarusProgress >= 1.0;

  /// Sholat module progress logic
  double get sholatProgress {
    if (sholatRecords.isEmpty) return 0.0;

    int totalPrayers = sholatRecords.length * 5;
    int completedPrayers = 0;

    for (var record in sholatRecords) {
      if (record.isSubuh) completedPrayers++;
      if (record.isDzuhur) completedPrayers++;
      if (record.isAshar) completedPrayers++;
      if (record.isMaghrib) completedPrayers++;
      if (record.isIsya) completedPrayers++;
    }

    return (completedPrayers / totalPrayers).clamp(0.0, 1.0);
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
