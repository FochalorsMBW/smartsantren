import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/access/access_cubit.dart';
import 'package:smartsantren/core/theme/app_colors.dart';
import 'package:smartsantren/core/widgets/solarium_avatar.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';
import 'package:smartsantren/core/widgets/solarium_empty_state.dart';
import 'package:smartsantren/features/mentor/data/models/santri_model.dart';
import 'package:smartsantren/features/mentor/domain/entities/santri_extensions.dart';
import 'package:smartsantren/core/widgets/solarium_skeleton.dart';

List<Widget> buildMentorOverviewSlivers({
  required List<SantriModel> santriList,
  required bool isLoading,
  required bool isDark,
  required Color accentColor,
  required AccessState access,
  required VoidCallback onShowRegistrationRequestDialog,
  required VoidCallback onShowAddSantriDialog,
  required VoidCallback onOpenDaftarBimbingan,
  required void Function(List<SantriModel> santriList)
  onShowQuickInputSetoranSheet,
  required void Function(SantriModel santri) onOpenSantriDetail,
}) {
  if (isLoading) {
    return [buildMentorLoadingSliver(accentColor: accentColor, isDark: isDark)];
  }

  final setoranMingguIni = _countSetoranMingguIni(santriList);
  final catatanTerisi = _catatanTerisiOverview(santriList);
  final prioritasSantri = _getPrioritasSantri(santriList);
  final hasQuickActions =
      access.mentorCanEditSantri ||
      access.mentorCanTransferSantri ||
      access.mentorCanInputSetoran;

  return [
    SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ringkasan',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 18,
                color: accentColor,
              ),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 520;
                final total = _MentorOverviewStatCard(
                  label: 'Total Santri',
                  value: '${santriList.length}',
                  icon: Icons.people_rounded,
                  color: accentColor,
                  isDark: isDark,
                );
                final setoran = _MentorOverviewStatCard(
                  label: 'Setoran Minggu Ini',
                  value: '$setoranMingguIni',
                  icon: Icons.history_edu_rounded,
                  color: accentColor,
                  isDark: isDark,
                );
                final catatan = _MentorOverviewStatCard(
                  label: 'Kelengkapan Catatan',
                  value: catatanTerisi,
                  icon: Icons.fact_check_rounded,
                  color: Colors.teal,
                  isDark: isDark,
                );

                if (!narrow) {
                  return Row(
                    children: [
                      Expanded(child: total),
                      const SizedBox(width: 10),
                      Expanded(child: setoran),
                      const SizedBox(width: 10),
                      Expanded(child: catatan),
                    ],
                  );
                }

                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: total),
                        const SizedBox(width: 10),
                        Expanded(child: setoran),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(children: [Expanded(child: catatan)]),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Aksi Cepat',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: AppColors.textSecondary(isDark),
              ),
            ),
            const SizedBox(height: 10),
            if (hasQuickActions)
              _MentorQuickActionWrap(
                actions: [
                  if (access.mentorCanEditSantri)
                    _MentorQuickActionButton(
                      icon: Icons.person_add_alt_1_rounded,
                      label: 'Ajukan Santri',
                      accentColor: accentColor,
                      onTap: onShowRegistrationRequestDialog,
                    ),
                  if (access.mentorCanTransferSantri)
                    _MentorQuickActionButton(
                      icon: Icons.person_add_rounded,
                      label: 'Tambah Santri',
                      accentColor: accentColor,
                      onTap: onShowAddSantriDialog,
                    ),
                  if (access.mentorCanInputSetoran)
                    _MentorQuickActionButton(
                      icon: Icons.add_task_rounded,
                      label: 'Input Setoran',
                      accentColor: accentColor,
                      onTap:
                          () => onShowQuickInputSetoranSheet(prioritasSantri),
                    ),
                ],
              )
            else
              _MentorLockedActionNotice(
                isDark: isDark,
                accentColor: accentColor,
              ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Santri Prioritas',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: AppColors.textPrimary(isDark),
                  ),
                ),
                TextButton(
                  onPressed: onOpenDaftarBimbingan,
                  child: Text(
                    'Lihat Semua',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w600,
                      color: accentColor,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
    if (prioritasSantri.isEmpty)
      SliverToBoxAdapter(
        child: buildMentorEmptyState(
          icon: Icons.people_outline,
          message: 'Belum ada santri bimbingan',
        ),
      )
    else
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final santri = prioritasSantri[index];
            final lastSetoranBadge = mentorDaysSinceLastSetoranBadge(santri);

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SolariumCard(
                margin: EdgeInsets.zero,
                borderRadius: 20,
                enableBlur: false,
                onTap: () => onOpenSantriDetail(santri),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      SolariumAvatar(
                        size: 44,
                        name: santri.name,
                        photoUrl: santri.photoUrl,
                        isDark: isDark,
                        accentColor: accentColor,
                        role: SolariumAvatarRole.santri,
                        gender: SolariumAvatarGenderParser.fromValue(
                          santri.personalia['gender'],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              santri.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Target: ${santri.activeTarget} - ${(santri.cumulativeProgress * 100).toInt()}%',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: AppColors.textSecondary(isDark),
                              ),
                            ),
                            if (lastSetoranBadge != null ||
                                santri.sholatProgress < 0.7)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    if (lastSetoranBadge != null)
                                      _MentorStatusBadge(
                                        label: lastSetoranBadge,
                                        color: Colors.orange,
                                      ),
                                    if (santri.sholatProgress < 0.7)
                                      const _MentorStatusBadge(
                                        label: 'Catatan sholat kurang',
                                        color: Colors.orange,
                                      ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accentSurface(accentColor, isDark),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Detail',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: accentColor,
                              ),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: accentColor,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }, childCount: prioritasSantri.length > 5 ? 5 : prioritasSantri.length),
        ),
      ),
  ];
}

List<Widget> buildMentorLaporanSlivers({
  required BuildContext context,
  required List<SantriModel> santriList,
  required bool isLoading,
  required bool isDark,
  required Color accentColor,
  required String laporanSegment,
  required ValueChanged<String> onLaporanSegmentChanged,
  required bool isExporting,
  required VoidCallback onExportPdf,
  void Function(SantriModel santri)? onOpenSantriDetail,
}) {
  final safeLaporanSegment = _normalizeLaporanSegment(laporanSegment);
  final now = DateTime.now();

  return [
    SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Laporan Bimbingan',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 18,
                color: accentColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Pantau tindak lanjut dan rekap catatan 7 hari terakhir.',
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textSecondary(isDark),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 14),
            _MentorLaporanSegmentSwitch(
              selected: safeLaporanSegment,
              accentColor: accentColor,
              isDark: isDark,
              onChanged: onLaporanSegmentChanged,
            ),
            const SizedBox(height: 10),
            _MentorReportNote(isDark: isDark, accentColor: accentColor),
            if (!isLoading && santriList.isNotEmpty) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: _MentorExportButton(
                  accentColor: accentColor,
                  compact: false,
                  isLoading: isExporting,
                  onTap: onExportPdf,
                ),
              ),
            ],
          ],
        ),
      ),
    ),
    if (safeLaporanSegment == 'tindak_lanjut')
      ..._buildMentorTindakLanjutSlivers(
        santriList: santriList,
        isLoading: isLoading,
        isDark: isDark,
        accentColor: accentColor,
        now: now,
        onOpenSantriDetail: onOpenSantriDetail,
      )
    else
      ..._buildMentorRekap7HariSlivers(
        santriList: santriList,
        isLoading: isLoading,
        isDark: isDark,
        accentColor: accentColor,
        now: now,
      ),
  ];
}

Widget buildMentorEmptyState({
  required IconData icon,
  required String message,
}) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.only(top: 40),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SolariumEmptyState(
          icon: icon,
          title: message,
          subtitle:
              'Progress bimbingan akan tampil setelah catatan mentor atau admin mulai terisi.',
          iconSize: 44,
        ),
      ),
    ),
  );
}

Widget buildMentorLoadingSliver({
  required Color accentColor,
  required bool isDark,
}) {
  return SliverToBoxAdapter(
    child: SolariumSkeleton(
      enabled: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: List.generate(
            5,
            (_) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SolariumCard(
                margin: EdgeInsets.zero,
                padding: const EdgeInsets.all(16),
                enableBlur: false,
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color:
                            isDark
                                ? Colors.white12
                                : Colors.black.withValues(alpha: 0.05),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 14,
                            width: 140,
                            decoration: BoxDecoration(
                              color:
                                  isDark
                                      ? Colors.white12
                                      : Colors.black.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            height: 11,
                            width: 90,
                            decoration: BoxDecoration(
                              color:
                                  isDark
                                      ? Colors.white12
                                      : Colors.black.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

String? mentorDaysSinceLastSetoranBadge(SantriModel santri) {
  if (santri.history.isEmpty) {
    return 'Belum pernah';
  }

  final lastSetoranDate = santri.history.last.date;
  final days = DateTime.now().difference(lastSetoranDate).inDays;
  return days >= 7 ? '$days hari' : null;
}

Color mentorGradeColor(String? grade) {
  switch (grade) {
    case 'A':
      return Colors.green;
    case 'B':
      return Colors.greenAccent.shade700;
    case 'C':
      return Colors.orange;
    case 'D':
      return Colors.red;
    default:
      return Colors.grey;
  }
}

String mentorAverageGrade(List<String> grades) {
  if (grades.isEmpty) {
    return '-';
  }

  final map = {'A': 4, 'B': 3, 'C': 2, 'D': 1};
  final avg =
      grades.fold<int>(0, (sum, grade) => sum + (map[grade] ?? 0)) /
      grades.length;

  if (avg >= 3.5) {
    return 'A';
  }
  if (avg >= 2.5) {
    return 'B';
  }
  if (avg >= 1.5) {
    return 'C';
  }
  return 'D';
}

List<Widget> _buildMentorTindakLanjutSlivers({
  required List<SantriModel> santriList,
  required bool isLoading,
  required bool isDark,
  required Color accentColor,
  required DateTime now,
  void Function(SantriModel santri)? onOpenSantriDetail,
}) {
  final summaries =
      santriList
          .map((santri) => _buildMentorReportSummary(santri, now))
          .toList();
  final followUpSummaries =
      summaries.where((summary) => summary.needsFollowUp).toList();

  return [
    if (isLoading)
      buildMentorLoadingSliver(accentColor: accentColor, isDark: isDark)
    else if (santriList.isEmpty)
      SliverToBoxAdapter(
        child: buildMentorEmptyState(
          icon: Icons.people_outline,
          message: 'Belum ada santri bimbingan.',
        ),
      )
    else if (followUpSummaries.isEmpty)
      SliverToBoxAdapter(
        child: buildMentorEmptyState(
          icon: Icons.check_circle_outline_rounded,
          message: 'Semua catatan 7 hari sudah lengkap.',
        ),
      )
    else
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            return _MentorFollowUpCard(
              summary: followUpSummaries[index],
              isDark: isDark,
              accentColor: accentColor,
              onOpenSantriDetail: onOpenSantriDetail,
            );
          }, childCount: followUpSummaries.length),
        ),
      ),
  ];
}

List<Widget> _buildMentorRekap7HariSlivers({
  required List<SantriModel> santriList,
  required bool isLoading,
  required bool isDark,
  required Color accentColor,
  required DateTime now,
}) {
  return [
    if (isLoading)
      buildMentorLoadingSliver(accentColor: accentColor, isDark: isDark)
    else if (santriList.isEmpty)
      SliverToBoxAdapter(
        child: buildMentorEmptyState(
          icon: Icons.people_outline,
          message: 'Belum ada santri bimbingan.',
        ),
      )
    else
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            return _MentorReportCard(
              summary: _buildMentorReportSummary(santriList[index], now),
              isDark: isDark,
              accentColor: accentColor,
            );
          }, childCount: santriList.length),
        ),
      ),
  ];
}

String _normalizeLaporanSegment(String segment) {
  switch (segment) {
    case 'rekap_7_hari':
    case 'catatan':
      return 'rekap_7_hari';
    case 'tindak_lanjut':
    case 'mingguan':
    default:
      return 'tindak_lanjut';
  }
}

_MentorReportSummary _buildMentorReportSummary(
  SantriModel santri,
  DateTime now,
) {
  final activeTarget = _activeSurahProgress(santri);
  final targetProgress =
      (activeTarget?.progress.clamp(0.0, 1.0) ?? 0.0).toDouble();
  final targetLabel = activeTarget?.formattedProgress ?? '-';
  final targetName = activeTarget?.surahName ?? 'Belum ada target';
  final setoran7Hari =
      santri.history.where((log) => _isInLastSevenDays(log.date, now)).length;
  final tilawahAyat7Hari = santri.tadarusHistory
      .where((log) => _isInLastSevenDays(log.date, now))
      .fold<int>(0, (sum, log) => sum + log.ayat);
  final wajibRecords7Hari =
      santri.sholatRecords
          .where(
            (record) =>
                record.trackingType == SholatRecord.trackingTypeWajib &&
                _isInLastSevenDays(record.date, now),
          )
          .toList();
  final sholatCompleteDays7Hari =
      wajibRecords7Hari
          .where(
            (record) =>
                record.trackedCount > 0 &&
                record.completedCount >= record.trackedCount,
          )
          .map((record) => _dateOnly(record.date))
          .toSet()
          .length;
  final hasIncompleteSholat = wajibRecords7Hari.any(
    (record) =>
        record.trackedCount > 0 && record.completedCount < record.trackedCount,
  );

  String followUpReason = 'Lengkap 7 hari';
  if (setoran7Hari == 0) {
    followUpReason = 'Belum ada setoran';
  } else if (tilawahAyat7Hari == 0) {
    followUpReason = 'Tilawah belum dicatat';
  } else if (sholatCompleteDays7Hari == 0) {
    followUpReason = 'Sholat belum dicatat';
  } else if (sholatCompleteDays7Hari < 7 || hasIncompleteSholat) {
    followUpReason = 'Sholat belum lengkap';
  }

  return _MentorReportSummary(
    santri: santri,
    activeTargetName: targetName,
    activeTargetLabel: targetLabel,
    activeTargetProgress: targetProgress,
    setoran7Hari: setoran7Hari,
    tilawahAyat7Hari: tilawahAyat7Hari,
    sholatDays7Hari: sholatCompleteDays7Hari,
    needsFollowUp: followUpReason != 'Lengkap 7 hari',
    followUpReason: followUpReason,
  );
}

SurahProgress? _activeSurahProgress(SantriModel santri) {
  if (santri.progressList.isEmpty) return null;
  for (final progress in santri.progressList) {
    if (!progress.isCompleted) return progress;
  }
  return santri.progressList.last;
}

bool _isInLastSevenDays(DateTime date, DateTime now) {
  final day = _dateOnly(date);
  final today = _dateOnly(now);
  final start = today.subtract(const Duration(days: 6));
  return !day.isBefore(start) && !day.isAfter(today);
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

Color _followUpColor(String reason) {
  if (reason.contains('setoran')) return Colors.orange;
  if (reason.contains('Tilawah')) return Colors.indigo;
  if (reason.contains('Sholat')) return Colors.teal;
  return Colors.green;
}

IconData _followUpIcon(String reason) {
  if (reason.contains('setoran')) return Icons.history_edu_rounded;
  if (reason.contains('Tilawah')) return Icons.menu_book_rounded;
  if (reason.contains('Sholat')) return Icons.mosque_rounded;
  return Icons.check_circle_rounded;
}

String _followUpDescription(_MentorReportSummary summary) {
  switch (summary.followUpReason) {
    case 'Belum ada setoran':
      return 'Belum ada sesi setoran hafalan dalam 7 hari. Prioritaskan pengecekan hafalan target aktif.';
    case 'Tilawah belum dicatat':
      return 'Setoran sudah tercatat, tetapi tilawah 7 hari belum masuk. Lengkapi catatan bacaan harian santri.';
    case 'Sholat belum dicatat':
      return 'Belum ada catatan sholat wajib lengkap dalam 7 hari. Cek input sholat wajib bersama santri binaan.';
    case 'Sholat belum lengkap':
      return 'Ada catatan sholat wajib, tetapi belum lengkap untuk periode 7 hari. Lengkapi hari yang belum tercatat.';
    default:
      return 'Catatan utama 7 hari terakhir sudah terbaca lengkap.';
  }
}

int _countSetoranMingguIni(List<SantriModel> santriList) {
  var count = 0;
  final now = DateTime.now();

  for (final santri in santriList) {
    for (final history in santri.history) {
      if (now.difference(history.date).inDays <= 7) {
        count++;
      }
    }
  }

  return count;
}

String _catatanTerisiOverview(List<SantriModel> santriList) {
  if (santriList.isEmpty) return '-';
  final filled =
      santriList.where((santri) {
        return santri.history.isNotEmpty ||
            santri.tadarusHistory.isNotEmpty ||
            santri.sholatRecords.isNotEmpty;
      }).length;
  return '${((filled / santriList.length) * 100).round()}%';
}

List<SantriModel> _getPrioritasSantri(List<SantriModel> santriList) {
  if (santriList.isEmpty) {
    return [];
  }

  final sorted = List<SantriModel>.from(santriList);
  sorted.sort((a, b) {
    final aLast = a.history.isEmpty ? null : a.history.last.date;
    final bLast = b.history.isEmpty ? null : b.history.last.date;
    if (aLast == null && bLast == null) {
      return 0;
    }
    if (aLast == null) {
      return 1;
    }
    if (bLast == null) {
      return -1;
    }
    return aLast.compareTo(bLast);
  });
  return sorted;
}

class _MentorOverviewStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isDark;

  const _MentorOverviewStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return SolariumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(12),
      borderRadius: 16,
      enableBlur: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: AppColors.textPrimary(isDark),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              color: AppColors.textSecondary(isDark),
              fontWeight: FontWeight.w500,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _MentorQuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accentColor;
  final VoidCallback onTap;

  const _MentorQuickActionButton({
    required this.icon,
    required this.label,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: accentColor.withValues(alpha: 0.2)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: accentColor),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: accentColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MentorQuickActionWrap extends StatelessWidget {
  final List<Widget> actions;

  const _MentorQuickActionWrap({required this.actions});

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 10.0;
        final isWide = constraints.maxWidth >= 640;
        final columns =
            actions.length == 1
                ? 1
                : isWide
                ? actions.length.clamp(1, 3)
                : 2;
        final itemWidth =
            (constraints.maxWidth - ((columns - 1) * spacing)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children:
              actions
                  .map((action) => SizedBox(width: itemWidth, child: action))
                  .toList(),
        );
      },
    );
  }
}

class _MentorLockedActionNotice extends StatelessWidget {
  final bool isDark;
  final Color accentColor;

  const _MentorLockedActionNotice({
    required this.isDark,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white70 : const Color(0xFF57534E);

    return SolariumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      glassVariant: SolariumGlassVariant.control,
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: isDark ? 0.18 : 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.lock_outline_rounded,
              size: 18,
              color: accentColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Aksi cepat mentor dikunci oleh admin.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MentorStatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _MentorStatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color == Colors.orange ? Colors.orange.shade800 : color,
        ),
      ),
    );
  }
}

class _MentorReportSummary {
  final SantriModel santri;
  final String activeTargetName;
  final String activeTargetLabel;
  final double activeTargetProgress;
  final int setoran7Hari;
  final int tilawahAyat7Hari;
  final int sholatDays7Hari;
  final bool needsFollowUp;
  final String followUpReason;

  const _MentorReportSummary({
    required this.santri,
    required this.activeTargetName,
    required this.activeTargetLabel,
    required this.activeTargetProgress,
    required this.setoran7Hari,
    required this.tilawahAyat7Hari,
    required this.sholatDays7Hari,
    required this.needsFollowUp,
    required this.followUpReason,
  });
}

class _MentorReportNote extends StatelessWidget {
  final bool isDark;
  final Color accentColor;

  const _MentorReportNote({required this.isDark, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return SolariumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      borderRadius: 14,
      glassVariant: SolariumGlassVariant.control,
      enableBlur: false,
      shadows: const [],
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 17, color: accentColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Rekap ini membaca catatan 7 hari terakhir, bukan penilaian kualitas ibadah santri.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                height: 1.35,
                color: AppColors.textSecondary(isDark),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MentorFollowUpCard extends StatelessWidget {
  final _MentorReportSummary summary;
  final bool isDark;
  final Color accentColor;
  final void Function(SantriModel santri)? onOpenSantriDetail;

  const _MentorFollowUpCard({
    required this.summary,
    required this.isDark,
    required this.accentColor,
    this.onOpenSantriDetail,
  });

  @override
  Widget build(BuildContext context) {
    final reasonColor = _followUpColor(summary.followUpReason);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SolariumCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.all(14),
        borderRadius: 18,
        enableBlur: false,
        useRepaintBoundary: true,
        onTap:
            onOpenSantriDetail == null
                ? null
                : () => onOpenSantriDetail!(summary.santri),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: reasonColor.withValues(alpha: isDark ? 0.18 : 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    _followUpIcon(summary.followUpReason),
                    color: reasonColor,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        summary.followUpReason,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: reasonColor,
                        ),
                      ),
                      Text(
                        summary.santri.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: AppColors.textPrimary(isDark),
                        ),
                      ),
                    ],
                  ),
                ),
                if (onOpenSantriDetail != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentSurface(accentColor, isDark),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Buka Detail',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: accentColor,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: accentColor,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              _followUpDescription(summary),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                height: 1.35,
                color: AppColors.textSecondary(isDark),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _MentorFollowUpMiniMetric(
                  label: 'Setoran',
                  value: '${summary.setoran7Hari} sesi',
                  color: accentColor,
                ),
                _MentorFollowUpMiniMetric(
                  label: 'Tilawah',
                  value: '${summary.tilawahAyat7Hari} ayat',
                  color: Colors.indigo,
                ),
                _MentorFollowUpMiniMetric(
                  label: 'Sholat',
                  value: '${summary.sholatDays7Hari}/7 hari',
                  color: Colors.teal,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MentorFollowUpMiniMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MentorFollowUpMiniMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.14 : 0.09),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$label: $value',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

class _MentorReportCard extends StatelessWidget {
  final _MentorReportSummary summary;
  final bool isDark;
  final Color accentColor;

  const _MentorReportCard({
    required this.summary,
    required this.isDark,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = summary.needsFollowUp ? Colors.orange : accentColor;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SolariumCard(
        margin: EdgeInsets.zero,
        enableBlur: false,
        useRepaintBoundary: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SolariumAvatar(
                  size: 44,
                  name: summary.santri.name,
                  photoUrl: summary.santri.photoUrl,
                  isDark: isDark,
                  accentColor: accentColor,
                  role: SolariumAvatarRole.santri,
                  gender: SolariumAvatarGenderParser.fromValue(
                    summary.santri.personalia['gender'],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        summary.santri.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        'Target: ${summary.activeTargetName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: AppColors.textSecondary(isDark),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    summary.followUpReason,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                      color:
                          statusColor == Colors.orange
                              ? Colors.orange.shade800
                              : statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _MentorReportMetricGrid(
              metrics: [
                _MentorReportMetricData(
                  label: 'Hafalan',
                  value: summary.activeTargetLabel,
                  icon: Icons.auto_stories_rounded,
                  color: accentColor,
                ),
                _MentorReportMetricData(
                  label: 'Setoran 7 Hari',
                  value: '${summary.setoran7Hari} sesi',
                  icon: Icons.history_edu_rounded,
                  color: accentColor,
                ),
                _MentorReportMetricData(
                  label: 'Tilawah 7 Hari',
                  value: '${summary.tilawahAyat7Hari} ayat',
                  icon: Icons.menu_book_rounded,
                  color: Colors.indigo,
                ),
                _MentorReportMetricData(
                  label: 'Sholat 7 Hari',
                  value: '${summary.sholatDays7Hari}/7 hari',
                  icon: Icons.mosque_rounded,
                  color: Colors.teal,
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: summary.activeTargetProgress,
                backgroundColor: AppColors.accentSurface(accentColor, isDark),
                color: accentColor,
                minHeight: 6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MentorReportMetricData {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MentorReportMetricData({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
}

class _MentorReportMetricGrid extends StatelessWidget {
  final List<_MentorReportMetricData> metrics;

  const _MentorReportMetricGrid({required this.metrics});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 8.0;
        final columns = constraints.maxWidth >= 620 ? 4 : 2;
        final itemWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children:
              metrics
                  .map(
                    (metric) => SizedBox(
                      width: itemWidth,
                      child: _MentorReportMetric(metric: metric),
                    ),
                  )
                  .toList(),
        );
      },
    );
  }
}

class _MentorReportMetric extends StatelessWidget {
  final _MentorReportMetricData metric;

  const _MentorReportMetric({required this.metric});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: metric.color.withValues(alpha: isDark ? 0.16 : 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(metric.icon, size: 15, color: metric.color),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  metric.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                    color: metric.color,
                  ),
                ),
                Text(
                  metric.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 9.5,
                    color: AppColors.textSecondary(isDark),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MentorLaporanSegmentSwitch extends StatelessWidget {
  final String selected;
  final Color accentColor;
  final bool isDark;
  final ValueChanged<String> onChanged;

  const _MentorLaporanSegmentSwitch({
    required this.selected,
    required this.accentColor,
    required this.isDark,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SolariumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(4),
      borderRadius: 16,
      glassVariant: SolariumGlassVariant.control,
      enableBlur: false,
      shadows: const [],
      child: Row(
        children: [
          _MentorLaporanSegmentOption(
            label: 'Tindak Lanjut',
            icon: Icons.pending_actions_rounded,
            selected: selected == 'tindak_lanjut',
            accentColor: accentColor,
            isDark: isDark,
            onTap: () => onChanged('tindak_lanjut'),
          ),
          const SizedBox(width: 4),
          _MentorLaporanSegmentOption(
            label: 'Rekap 7 Hari',
            icon: Icons.assignment_turned_in_rounded,
            selected: selected == 'rekap_7_hari',
            accentColor: accentColor,
            isDark: isDark,
            onTap: () => onChanged('rekap_7_hari'),
          ),
        ],
      ),
    );
  }
}

class _MentorLaporanSegmentOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color accentColor;
  final bool isDark;
  final VoidCallback onTap;

  const _MentorLaporanSegmentOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.accentColor,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final foreground =
        selected
            ? AppColors.onAccent(accentColor)
            : AppColors.textSecondary(isDark);

    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: selected ? null : onTap,
            borderRadius: BorderRadius.circular(12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: selected ? accentColor : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 17, color: foreground),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        color: foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MentorExportButton extends StatelessWidget {
  final Color accentColor;
  final bool compact;
  final bool isLoading;
  final VoidCallback onTap;

  const _MentorExportButton({
    required this.accentColor,
    required this.compact,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: compact ? null : const BoxConstraints(minHeight: 48),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 14,
            vertical: compact ? 8 : 10,
          ),
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: accentColor.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isLoading)
                SizedBox(
                  width: compact ? 16 : 18,
                  height: compact ? 16 : 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                  ),
                )
              else
                Icon(
                  Icons.picture_as_pdf_rounded,
                  size: compact ? 18 : 20,
                  color: accentColor,
                ),
              SizedBox(width: compact ? 6 : 8),
              Text(
                isLoading ? 'Menyiapkan...' : 'Ekspor Laporan',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w700,
                  fontSize: compact ? 12 : 13,
                  color: accentColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
