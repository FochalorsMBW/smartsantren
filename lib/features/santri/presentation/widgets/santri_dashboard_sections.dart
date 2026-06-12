import 'dart:convert';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/utils/quran_data.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';
import 'package:smartsantren/core/widgets/solarium_toast.dart';
import 'package:smartsantren/features/mentor/data/models/santri_model.dart';
import 'package:smartsantren/features/mentor/domain/entities/santri_extensions.dart';

import '../cubit/santri_cubit.dart';
import 'santri_sholat_dialog.dart';
import 'santri_tadarus_dialog.dart';

List<Widget> buildSantriHafalanSlivers({
  required BuildContext context,
  required bool isDark,
  required Color accentColor,
  required SantriModel santri,
}) {
  return [
    SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: _buildAttendanceCard(context, isDark, santri, accentColor),
      ),
    ),
    SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Row(
          children: [
            _statCard(
              context,
              isDark,
              'Progress',
              '${(santri.cumulativeProgress * 100).toStringAsFixed(0)}%',
              Icons.trending_up,
              accentColor,
            ),
            const SizedBox(width: 10),
            _statCard(
              context,
              isDark,
              'Setoran',
              '${santri.history.length}',
              Icons.menu_book_outlined,
              accentColor,
            ),
            const SizedBox(width: 10),
            _statCard(
              context,
              isDark,
              'Rata-rata',
              _averageGrade(santri.history),
              Icons.grade_outlined,
              accentColor,
            ),
          ],
        ),
      ),
    ),
    SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        child: SolariumCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Grafik Progress Hafalan',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: accentColor,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Bulan Ini',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: accentColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: _SantriProgressChart(santri: santri),
              ),
            ],
          ),
        ),
      ),
    ),
    SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 8),
        child: _buildSurahTargetsList(context, isDark, santri),
      ),
    ),
    SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Text(
          'Riwayat Setoran Terbaru',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: accentColor,
          ),
        ),
      ),
    ),
    SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) =>
            _buildHistoryItem(context, santri.history[index], isDark),
        childCount: santri.history.length,
      ),
    ),
    if (santri.history.isEmpty)
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Center(
            child: Text(
              'Belum ada riwayat setoran',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.grey,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ),
      ),
    const SliverToBoxAdapter(child: SizedBox(height: 100)),
  ];
}

List<Widget> buildSantriTadarusSlivers({
  required BuildContext context,
  required bool isDark,
  required Color accentColor,
  required SantriModel santri,
}) {
  return [
    SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Row(
          children: [
            _statCard(
              context,
              isDark,
              'Khatam',
              '${(santri.tadarusProgress * 100).toStringAsFixed(0)}%',
              Icons.menu_book,
              accentColor,
            ),
            const SizedBox(width: 10),
            _statCard(
              context,
              isDark,
              'Streak',
              '${santri.tadarusStreakDays} Hari',
              Icons.local_fire_department,
              Colors.deepOrange,
            ),
          ],
        ),
      ),
    ),
    SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        child: SolariumCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Target Khatam',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  Icon(Icons.flag, color: accentColor),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Perjalanan mengkhatamkan Al-Qur\'an dari Al-Baqarah sampai An-Nas.',
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: santri.tadarusProgress,
                  minHeight: 10,
                  backgroundColor:
                      isDark ? Colors.white10 : Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${(santri.tadarusProgress * 100).toStringAsFixed(1)}% / 100%',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        child: ElevatedButton.icon(
          onPressed: () async {
            final result = await showDialog<TadarusLog>(
              context: context,
              builder: (context) => SantriTadarusDialog(santri: santri),
            );

            if (!context.mounted) return;
            if (result != null) {
              context.read<SantriCubit>().addTadarusLog(result);
              AppPopup.success(
                context,
                'Berhasil mencatat Tilawah: ${result.surahName} (Ayat ${result.ayat})',
              );
            }
          },
          icon: const Icon(Icons.add),
          label: Text(
            'Catat Bacaan Hari Ini',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: accentColor,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    ),
    const SliverToBoxAdapter(child: SizedBox(height: 100)),
  ];
}

List<Widget> buildSantriSholatSlivers({
  required BuildContext context,
  required bool isDark,
  required Color accentColor,
  required SantriModel santri,
}) {
  final todayRecord =
      santri.todaySunnahRecord ?? SholatRecord.sunnah(date: DateTime.now());
  final checklistItems = todayRecord.checklistItems;

  return [
    SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Row(
          children: [
            _statCard(
              context,
              isDark,
              'Konsisten',
              '${(santri.sholatProgress * 100).toStringAsFixed(0)}%',
              Icons.mosque,
              accentColor,
            ),
            const SizedBox(width: 10),
            _statCard(
              context,
              isDark,
              'Hari Ini',
              '${todayRecord.completedCount}/${todayRecord.trackedCount}',
              Icons.star_border,
              accentColor,
            ),
          ],
        ),
      ),
    ),
    SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        child: SolariumCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Checklist Hari Ini',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Sholat Sunnah',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: accentColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              for (final item in checklistItems) ...[
                const Divider(height: 1, thickness: 1),
                _buildSholatTile(
                  context: context,
                  name: item.label,
                  subtitle: item.subtitle,
                  icon: item.icon,
                  color: _sholatTileColor(item.label),
                  isDark: isDark,
                  isDone: item.done,
                ),
              ],
            ],
          ),
        ),
      ),
    ),
    SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        child: ElevatedButton.icon(
          onPressed: () async {
            final result = await showDialog<SholatRecord>(
              context: context,
              builder:
                  (context) => SantriSholatDialog(
                    santri: santri,
                    trackingType: SholatRecord.trackingTypeSunnah,
                  ),
            );

            if (!context.mounted) return;
            if (result != null) {
              context.read<SantriCubit>().addSholatRecord(result);
              final count = result.completedCount;
              if (count > 0) {
                AppPopup.success(
                  context,
                  'MasyaAllah! Kamu telah melaksanakan $count Sholat Sunnah hari ini.',
                );
              }
            }
          },
          icon: const Icon(Icons.star_border),
          label: Text(
            'Lapor Sholat Sunnah',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: isDark ? Colors.white12 : Colors.grey.shade200,
            foregroundColor: isDark ? Colors.white : Colors.black87,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    ),
    const SliverToBoxAdapter(child: SizedBox(height: 100)),
  ];
}

Widget _buildSholatTile({
  required BuildContext context,
  required String name,
  required String subtitle,
  required IconData icon,
  required Color color,
  required bool isDark,
  required bool isDone,
}) {
  return ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    leading: Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 22),
    ),
    title: Text(
      name,
      style: GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.bold,
        fontSize: 16,
        color: isDark ? Colors.white : Colors.black87,
      ),
    ),
    subtitle: Text(
      subtitle,
      style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.grey),
    ),
    trailing: Icon(
      isDone ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
      color:
          isDone
              ? Theme.of(context).colorScheme.primary
              : (isDark ? Colors.white24 : Colors.black26),
      size: 24,
    ),
  );
}

Color _sholatTileColor(String label) {
  switch (label) {
    case 'Dhuha':
      return Colors.orange;
    case 'Tahajjud':
      return Colors.indigo;
    case 'Witir':
      return Colors.deepPurple;
    case 'Rawatib':
      return Colors.teal;
    default:
      return Colors.blueGrey;
  }
}

Widget _buildSurahTargetsList(
  BuildContext context,
  bool isDark,
  SantriModel santri,
) {
  final activeTargets =
      santri.progressList.where((p) => !p.isCompleted).toList();

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text(
          'Target Surah Kamu',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
      ),
      const SizedBox(height: 12),
      if (activeTargets.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: SolariumCard(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Text('🎉', style: TextStyle(fontSize: 24)),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Semua target surah kamu telah selesai! Hubungi mentor untuk menambah target baru.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: isDark ? Colors.white70 : Colors.black87,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        )
      else
        ...activeTargets.map((progress) {
          final surah = QuranData.getSurahByName(progress.surahName);
          final maxAyahs = surah?.numberOfAyahs ?? 0;
          final isDone = progress.isCompleted;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: SolariumCard(
              padding: const EdgeInsets.all(16),
              margin: EdgeInsets.zero,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color:
                          isDone
                              ? Colors.green.withValues(alpha: 0.1)
                              : Colors.orange.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isDone ? Icons.check_circle : Icons.bookmark_added,
                      color: isDone ? Colors.green : Colors.orange,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          progress.surahName,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (!isDone)
                          Text(
                            'Ayat ${progress.completedAyahs} dari $maxAyahs',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          )
                        else
                          Text(
                            'Selesai 100%',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              color: Colors.green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        if (!isDone) ...[
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress.progress,
                              minHeight: 6,
                              backgroundColor:
                                  isDark
                                      ? Colors.white10
                                      : Colors.grey.shade200,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.orange,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (isDone)
                    const Icon(Icons.verified, color: Colors.green, size: 28)
                  else
                    Text(
                      '${(progress.progress * 100).toStringAsFixed(0)}%',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
    ],
  );
}

Widget _buildAttendanceCard(
  BuildContext context,
  bool isDark,
  SantriModel santri,
  Color accentColor,
) {
  final todayStr = DateTime.now().toIso8601String().substring(0, 10);
  List<String> attendanceList = [];
  final existingJson = santri.personalia['attendance'];
  if (existingJson != null && existingJson.isNotEmpty) {
    try {
      final decoded = jsonDecode(existingJson);
      if (decoded is List) {
        attendanceList = decoded.cast<String>();
      }
    } catch (_) {}
  }

  final isAlreadyPresent = attendanceList.contains(todayStr);

  return SolariumCard(
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Absensi Kehadiran',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tandai kehadiranmu hari ini',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color:
                    isAlreadyPresent
                        ? Colors.green.withValues(alpha: 0.12)
                        : Colors.orange.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isAlreadyPresent
                        ? Icons.check_circle_outline
                        : Icons.error_outline,
                    size: 14,
                    color: isAlreadyPresent ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isAlreadyPresent ? 'Sudah Hadir' : 'Belum Absen',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isAlreadyPresent ? Colors.green : Colors.orange,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (!isAlreadyPresent) ...[
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                context.read<SantriCubit>().recordAttendance();
                SolariumToast.showSuccess(
                  context,
                  'Absen kehadiran berhasil dicatat!',
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                'Absen Sekarang',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
        Text(
          'Riwayat Kehadiran 7 Hari Terakhir',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: isDark ? Colors.white70 : Colors.black54,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(7, (index) {
            final day = DateTime.now().subtract(Duration(days: 6 - index));
            final dayStr = day.toIso8601String().substring(0, 10);
            final hasAttended = attendanceList.contains(dayStr);

            final indonesianDays = [
              'Min',
              'Sen',
              'Sel',
              'Rab',
              'Kam',
              'Jum',
              'Sab',
            ];
            final dayName = indonesianDays[day.weekday % 7];

            return Expanded(
              child: Column(
                children: [
                  Text(
                    dayName,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color:
                          hasAttended
                              ? Colors.green.withValues(alpha: 0.15)
                              : (isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.grey.shade100),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color:
                            hasAttended
                                ? Colors.green.withValues(alpha: 0.5)
                                : (isDark
                                    ? Colors.white12
                                    : Colors.grey.shade300),
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child:
                          hasAttended
                              ? const Icon(
                                Icons.check,
                                size: 16,
                                color: Colors.green,
                              )
                              : Text(
                                day.day.toString(),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      isDark
                                          ? Colors.grey.shade400
                                          : Colors.grey.shade600,
                                ),
                              ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ],
    ),
  );
}

Widget _statCard(
  BuildContext context,
  bool isDark,
  String label,
  String value,
  IconData icon,
  Color accent,
) {
  return Expanded(
    child: SolariumCard(
      padding: const EdgeInsets.all(14),
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent, size: 20),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _buildHistoryItem(BuildContext context, SetoranLog log, bool isDark) {
  final isSelesai = log.grade != '-';
  final formattedDate = '${log.date.day}/${log.date.month}/${log.date.year}';

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
    child: SolariumSurface(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor:
                isSelesai
                    ? Colors.green.withValues(alpha: 0.1)
                    : Colors.amber.withValues(alpha: 0.1),
            child: Icon(
              isSelesai ? Icons.check_circle : Icons.pending,
              color: isSelesai ? Colors.green : Colors.amber,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${log.surahName}: ${log.startAyat}-${log.endAyat}',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                Text(
                  '${log.type} • $formattedDate',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color:
                  isSelesai
                      ? Colors.green.withValues(alpha: 0.1)
                      : Colors.grey.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Nilai: ${log.grade}',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: isSelesai ? Colors.green : Colors.grey,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

String _averageGrade(List<SetoranLog> history) {
  final grades =
      history.map((log) => log.grade).where((grade) => grade != '-').toList();
  if (grades.isEmpty) return '-';

  const scores = {'A': 4, 'B': 3, 'C': 2, 'D': 1};
  final average =
      grades.fold<int>(0, (sum, grade) => sum + (scores[grade] ?? 0)) /
      grades.length;

  if (average >= 3.5) return 'A';
  if (average >= 2.5) return 'B';
  if (average >= 1.5) return 'C';
  return 'D';
}

class _SantriProgressChart extends StatelessWidget {
  const _SantriProgressChart({required this.santri});

  final SantriModel santri;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = theme.colorScheme.primary;
    final lineColor = isDark ? accentColor.withValues(alpha: 0.8) : accentColor;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine:
              (value) => FlLine(
                color: Colors.grey.withValues(alpha: 0.15),
                strokeWidth: 1,
              ),
        ),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              getTitlesWidget: (value, meta) {
                const style = TextStyle(color: Colors.grey, fontSize: 10);
                const labels = {1: 'Mg 1', 3: 'Mg 2', 5: 'Mg 3', 7: 'Mg 4'};
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  child: Text(labels[value.toInt()] ?? '', style: style),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              getTitlesWidget:
                  (value, meta) => SideTitleWidget(
                    axisSide: meta.axisSide,
                    child: Text(
                      '${value.toInt()}%',
                      softWrap: false,
                      style: const TextStyle(color: Colors.grey, fontSize: 10),
                    ),
                  ),
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: 8,
        minY: 0,
        maxY: 100,
        lineBarsData: [
          LineChartBarData(
            spots: _progressSpots(santri),
            isCurved: true,
            color: lineColor,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter:
                  (spot, _, __, ___) => FlDotCirclePainter(
                    radius: 4,
                    color: lineColor,
                    strokeWidth: 2,
                    strokeColor: Colors.white,
                  ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  lineColor.withValues(alpha: 0.3),
                  lineColor.withValues(alpha: 0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<FlSpot> _progressSpots(SantriModel santri) {
    final progress = (santri.cumulativeProgress * 100).clamp(0, 100).toDouble();
    final quarter = (progress * 0.25).toDouble();
    final half = (progress * 0.55).toDouble();
    final threeQuarter = (progress * 0.8).toDouble();

    return [
      const FlSpot(0, 0),
      FlSpot(2, quarter),
      FlSpot(4, half),
      FlSpot(6, threeQuarter),
      FlSpot(8, progress),
    ];
  }
}
