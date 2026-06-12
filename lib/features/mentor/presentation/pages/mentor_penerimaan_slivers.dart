import 'package:flutter/material.dart';

import 'package:smartsantren/core/theme/app_colors.dart';
import 'package:smartsantren/core/theme/app_typography.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';
import 'package:smartsantren/core/access/access_cubit.dart';

import '../../data/models/santri_model.dart';
import '../../domain/entities/santri_extensions.dart';
import '../cubit/mentor_state.dart';
import '../widgets/mentor_dashboard_sections.dart';

/// Mentor Penerimaan Setoran slivers — extracted from mentor_dashboard_page.dart.
///
/// Contains:
/// - [buildPenerimaanSetoranSlivers] — setoran timeline + filter logic
/// - [showPenerimaanFilterSheet] — bottom sheet for period/santri/type filter

List<Widget> buildPenerimaanSetoranSlivers({
  required BuildContext context,
  required MentorState state,
  required List<SantriModel> santriList,
  required bool isLoading,
  required bool isDark,
  required Color accentColor,
  required AccessState access,
  required String filterPeriod,
  required String? filterSantriId,
  required String filterType,
  required void Function(String period, String? santriId, String type)
  onFilterChanged,
}) {
  final now = DateTime.now();
  final allSetoran = <Map<String, dynamic>>[];
  for (final santri in santriList) {
    if (filterSantriId != null &&
        filterSantriId.isNotEmpty &&
        santri.id != filterSantriId) {
      continue;
    }
    for (final log in santri.history) {
      if (filterPeriod != 'semua') {
        final days = now.difference(log.date).inDays;
        if (filterPeriod == '7hari' && days > 7) continue;
        if (filterPeriod == '30hari' && days > 30) continue;
      }
      if (filterType != 'semua' && log.type != filterType) continue;
      allSetoran.add({'santri': santri, 'log': log});
    }
  }
  allSetoran.sort((a, b) {
    final la = a['log'] as SetoranLog;
    final lb = b['log'] as SetoranLog;
    return lb.date.compareTo(la.date);
  });

  return [
    SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Penerimaan Setoran',
              style: AppTypography.displayMedium(color: accentColor),
            ),
            const SizedBox(height: 4),
            Text(
              'Riwayat setoran hafalan dari santri bimbingan',
              style: AppTypography.bodySmall(isDark: isDark),
            ),
            const SizedBox(height: 14),
            Text(
              _penerimaanFilterSummary(
                santriList,
                filterPeriod,
                filterSantriId,
                filterType,
              ),
              style: AppTypography.labelMedium(isDark: isDark),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 48,
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed:
                    () => showPenerimaanFilterSheet(
                      context,
                      santriList: santriList,
                      period: filterPeriod,
                      santriId: filterSantriId,
                      type: filterType,
                      accentColor: accentColor,
                      isDark: isDark,
                      onApply: onFilterChanged,
                    ),
                icon: Icon(Icons.filter_list_rounded, color: accentColor),
                label: Text(
                  'Filter',
                  style: AppTypography.bodyBold(color: accentColor),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: accentColor,
                  backgroundColor: AppColors.surfaceControl(isDark),
                  side: BorderSide(color: accentColor.withValues(alpha: 0.5)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    if (isLoading)
      buildMentorLoadingSliver(accentColor: accentColor, isDark: isDark)
    else if (allSetoran.isEmpty)
      SliverToBoxAdapter(
        child: buildMentorEmptyState(
          icon: Icons.inbox_outlined,
          message: 'Belum ada setoran masuk',
        ),
      )
    else
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final santri = allSetoran[index]['santri'] as SantriModel;
            final log = allSetoran[index]['log'] as SetoranLog;
            final gradeColor = mentorGradeColor(log.grade);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SolariumCard(
                margin: EdgeInsets.zero,
                borderRadius: 20,
                enableBlur: false,
                useRepaintBoundary: true,
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.menu_book,
                        color: accentColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            santri.name,
                            style: AppTypography.bodyBold(isDark: isDark),
                          ),
                          Text(
                            '${log.surahName} - Ayat ${log.ayat}',
                            style: AppTypography.labelMedium(isDark: isDark),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${log.date.day}/${log.date.month}/${log.date.year}',
                            style: AppTypography.labelSmall(isDark: isDark),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: gradeColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        log.grade,
                        style: AppTypography.bodyBold(color: gradeColor),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }, childCount: allSetoran.length),
        ),
      ),
  ];
}

// ─── Filter Sheet ──────────────────────────────────────────────────────────

void showPenerimaanFilterSheet(
  BuildContext context, {
  required List<SantriModel> santriList,
  required String period,
  required String? santriId,
  required String type,
  required Color accentColor,
  required bool isDark,
  required void Function(String period, String? santriId, String type) onApply,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      var localPeriod = period;
      String? localSantriId = santriId;
      if (localSantriId != null &&
          localSantriId.isNotEmpty &&
          !santriList.any((s) => s.id == localSantriId)) {
        localSantriId = null;
      }
      var localType = type;

      return StatefulBuilder(
        builder: (ctx, setModal) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(ctx).bottom,
            ),
            child: SolariumCard(
              margin: EdgeInsets.zero,
              padding: EdgeInsets.zero,
              borderRadius: 24,
              enableBlur: true,
              blurSigma: 18,
              glassVariant: SolariumGlassVariant.modal,
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(ctx).height * 0.86,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.borderSubtle(isDark),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                    child: Text(
                      'Filter setoran',
                      style: AppTypography.displaySmall(color: accentColor),
                    ),
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Periode',
                            style: AppTypography.bodyBold(isDark: isDark),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _SolariumFilterChip(
                                label: 'Semua',
                                selected: localPeriod == 'semua',
                                onTap:
                                    () => setModal(() => localPeriod = 'semua'),
                                accentColor: accentColor,
                                isDark: isDark,
                              ),
                              _SolariumFilterChip(
                                label: '7 Hari',
                                selected: localPeriod == '7hari',
                                onTap:
                                    () => setModal(() => localPeriod = '7hari'),
                                accentColor: accentColor,
                                isDark: isDark,
                              ),
                              _SolariumFilterChip(
                                label: '30 Hari',
                                selected: localPeriod == '30hari',
                                onTap:
                                    () =>
                                        setModal(() => localPeriod = '30hari'),
                                accentColor: accentColor,
                                isDark: isDark,
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Santri',
                            style: AppTypography.bodyBold(isDark: isDark),
                          ),
                          const SizedBox(height: 10),
                          DropdownButtonFormField<String?>(
                            initialValue: localSantriId,
                            isExpanded: true,
                            dropdownColor: AppColors.glassModal(isDark),
                            style: AppTypography.bodyMedium(isDark: isDark),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppColors.surfaceControl(isDark),
                              hintStyle: AppTypography.bodyMedium(
                                color: AppColors.textTertiary(isDark),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                  color: AppColors.borderSubtle(isDark),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                  color: accentColor.withValues(alpha: 0.55),
                                  width: 1.4,
                                ),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                  color: AppColors.borderSubtle(isDark),
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                            hint: const Text('Semua santri'),
                            items: [
                              const DropdownMenuItem<String?>(
                                value: null,
                                child: Text('Semua santri'),
                              ),
                              ...santriList.map(
                                (s) => DropdownMenuItem<String?>(
                                  value: s.id,
                                  child: Text(
                                    s.name,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (v) => setModal(() => localSantriId = v),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Tipe setoran',
                            style: AppTypography.bodyBold(isDark: isDark),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _SolariumFilterChip(
                                label: 'Semua Tipe',
                                selected: localType == 'semua',
                                onTap:
                                    () => setModal(() => localType = 'semua'),
                                accentColor: accentColor,
                                isDark: isDark,
                              ),
                              _SolariumFilterChip(
                                label: 'Ziyadah',
                                selected: localType == 'Ziyadah',
                                onTap:
                                    () => setModal(() => localType = 'Ziyadah'),
                                accentColor: accentColor,
                                isDark: isDark,
                              ),
                              _SolariumFilterChip(
                                label: 'Muroja\'ah',
                                selected: localType == 'Muroja\'ah',
                                onTap:
                                    () => setModal(
                                      () => localType = 'Muroja\'ah',
                                    ),
                                accentColor: accentColor,
                                isDark: isDark,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    child: SizedBox(
                      height: 48,
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          onApply(localPeriod, localSantriId, localType);
                          Navigator.pop(ctx);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: accentColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          'Terapkan',
                          style: AppTypography.bodyBold(
                            color: AppColors.onAccent(accentColor),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

// ─── Private Helpers ───────────────────────────────────────────────────────

String _penerimaanFilterSummary(
  List<SantriModel> santriList,
  String filterPeriod,
  String? filterSantriId,
  String filterType,
) {
  final periodLabel =
      filterPeriod == 'semua'
          ? 'Semua periode'
          : filterPeriod == '7hari'
          ? '7 hari terakhir'
          : '30 hari terakhir';
  var santriLabel = 'Semua santri';
  if (filterSantriId != null && filterSantriId.isNotEmpty) {
    for (final s in santriList) {
      if (s.id == filterSantriId) {
        santriLabel = s.name;
        break;
      }
    }
  }
  final typeLabel = filterType == 'semua' ? 'Semua tipe' : filterType;
  return '$periodLabel - $santriLabel - $typeLabel';
}

class _SolariumFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color accentColor;
  final bool isDark;

  const _SolariumFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.accentColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          constraints: const BoxConstraints(minWidth: 96, minHeight: 42),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? accentColor : AppColors.surfaceControl(isDark),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? accentColor : AppColors.border(isDark),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.labelMedium(
              color:
                  selected
                      ? AppColors.onAccent(accentColor)
                      : AppColors.textPrimary(isDark),
            ).copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
