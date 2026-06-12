import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:smartsantren/core/theme/app_colors.dart';
import 'package:smartsantren/core/theme/app_typography.dart';
import 'package:smartsantren/core/widgets/solarium_avatar.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';
import 'package:smartsantren/core/widgets/solarium_skeleton.dart';
import 'package:smartsantren/core/widgets/solarium_toast.dart';
import 'package:smartsantren/features/admin/presentation/cubit/admin_cubit.dart';
import 'package:smartsantren/features/auth/data/models/user_model.dart';
import 'package:smartsantren/features/mentor/data/models/santri_model.dart';
import 'package:smartsantren/features/mentor/domain/entities/santri_search_index.dart';
import 'package:smartsantren/features/notifications/presentation/cubit/notification_cubit.dart';

enum _BinaanFilter { semua, adaBinaan, kosong, belumDibina }

enum _BinaanSort { nama, jumlah }

String _mentorDisplayCode(UserModel mentor) {
  final explicitCode = mentor.personalia['mentorCode'];
  if (explicitCode != null && explicitCode.trim().isNotEmpty) {
    return explicitCode.trim();
  }
  final numeric = int.tryParse(mentor.id);
  if (numeric != null) return 'M${numeric.toString().padLeft(3, '0')}';
  if (mentor.id.toUpperCase().startsWith('M')) return mentor.id.toUpperCase();
  final clean = SantriSearchIndex.normalize(mentor.id).replaceAll(' ', '');
  return 'M${clean.toUpperCase()}';
}

extension _BinaanFilterLabel on _BinaanFilter {
  String get label {
    switch (this) {
      case _BinaanFilter.semua:
        return 'Semua';
      case _BinaanFilter.adaBinaan:
        return 'Ada Binaan';
      case _BinaanFilter.kosong:
        return 'Kosong';
      case _BinaanFilter.belumDibina:
        return 'Belum Dibina';
    }
  }

  IconData get icon {
    switch (this) {
      case _BinaanFilter.semua:
        return Icons.grid_view_rounded;
      case _BinaanFilter.adaBinaan:
        return Icons.groups_rounded;
      case _BinaanFilter.kosong:
        return Icons.person_add_disabled_rounded;
      case _BinaanFilter.belumDibina:
        return Icons.assignment_late_rounded;
    }
  }
}

class _MentorAssignmentGroup {
  final UserModel? mentor;
  final List<SantriModel> santris;
  final int totalSantriCount;
  final bool isUnassigned;

  const _MentorAssignmentGroup({
    required this.mentor,
    required this.santris,
    required this.totalSantriCount,
    this.isUnassigned = false,
  });

  String get key => isUnassigned ? '__unassigned__' : mentor!.id;
  String get title => isUnassigned ? 'Belum Ada Pembimbing' : mentor!.name;
  String get subtitle {
    if (isUnassigned) return 'Perlu segera ditugaskan';
    return 'Aktif';
  }
}

class SantriManagementScreen extends StatefulWidget {
  const SantriManagementScreen({super.key});

  @override
  State<SantriManagementScreen> createState() => _SantriManagementScreenState();
}

class _SantriManagementScreenState extends State<SantriManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _expandedGroupKeys = <String>{};

  String _searchQuery = '';
  _BinaanFilter _filter = _BinaanFilter.semua;
  _BinaanSort _sort = _BinaanSort.nama;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = theme.colorScheme.primary;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth <= 360 ? 18.0 : 24.0;

    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        if (state is AdminLoading || state is AdminInitial) {
          return SolariumSkeleton(
            enabled: true,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                0,
                horizontalPadding,
                120,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLoadingSummary(isDark, accentColor),
                  const SizedBox(height: 18),
                  _buildSectionHeader(isDark),
                  const SizedBox(height: 16),
                  _buildSearchBar(isDark, accentColor),
                  const SizedBox(height: 14),
                  _buildLoadingCards(isDark),
                ],
              ),
            ),
          );
        }

        if (state is! AdminLoaded) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              28,
              horizontalPadding,
              120,
            ),
            child: _buildEmptyState(
              isDark,
              accentColor,
              title: 'Gagal memuat data',
              subtitle: 'Coba muat ulang halaman untuk melihat penugasan.',
              icon: Icons.error_outline_rounded,
            ),
          );
        }

        final unassignedCount = _countUnassigned(state);
        final groups = _buildAssignmentGroups(state);
        final maxCount = groups.fold<int>(
          0,
          (maxValue, group) =>
              group.isUnassigned
                  ? maxValue
                  : math.max(maxValue, group.totalSantriCount),
        );

        return Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            0,
            horizontalPadding,
            126,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSummaryChips(state, unassignedCount, isDark, accentColor),
              const SizedBox(height: 18),
              _buildSectionHeader(isDark),
              const SizedBox(height: 16),
              _buildSearchBar(isDark, accentColor),
              const SizedBox(height: 12),
              _buildFilterAndSortControls(isDark, accentColor),
              const SizedBox(height: 18),
              if (groups.isEmpty)
                _buildEmptyState(
                  isDark,
                  accentColor,
                  title: 'Tidak ada kelompok cocok',
                  subtitle: 'Ubah kata kunci, filter, atau urutan data.',
                  icon: Icons.manage_search_rounded,
                )
              else
                ...groups.map(
                  (group) => _buildMentorAssignmentCard(
                    context,
                    group,
                    maxCount: maxCount,
                    isDark: isDark,
                    accentColor: accentColor,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoadingSummary(bool isDark, Color accentColor) {
    return Row(
      children: [
        Expanded(child: _buildSummaryChipSkeleton(isDark)),
        const SizedBox(width: 8),
        Expanded(child: _buildSummaryChipSkeleton(isDark)),
        const SizedBox(width: 8),
        Expanded(child: _buildSummaryChipSkeleton(isDark)),
      ],
    );
  }

  Widget _buildSummaryChipSkeleton(bool isDark) {
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: isDark ? Colors.white10 : Colors.black12,
        borderRadius: BorderRadius.circular(18),
      ),
    );
  }

  Widget _buildLoadingCards(bool isDark) {
    return Column(
      children: List.generate(
        4,
        (index) => SolariumCard(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(16),
          borderRadius: 18,
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white10 : Colors.black12,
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
                      width: 150,
                      color: isDark ? Colors.white10 : Colors.black12,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 10,
                      width: 92,
                      color: isDark ? Colors.white10 : Colors.black12,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryChips(
    AdminLoaded state,
    int unassignedCount,
    bool isDark,
    Color accentColor,
  ) {
    final chips = [
      _buildSummaryChip(
        icon: Icons.supervisor_account_rounded,
        value: '${state.totalMentorCount}',
        label: 'Mentor',
        color: accentColor,
        isDark: isDark,
      ),
      _buildSummaryChip(
        icon: Icons.school_rounded,
        value: '${state.totalSantriCount}',
        label: 'Santri',
        color: Colors.teal,
        isDark: isDark,
      ),
      _buildSummaryChip(
        icon: Icons.assignment_late_rounded,
        value: '$unassignedCount',
        label: 'Belum Dibina',
        color: unassignedCount > 0 ? Colors.orangeAccent : accentColor,
        isDark: isDark,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 380) {
          return Row(
            children: [
              Expanded(child: chips[0]),
              const SizedBox(width: 8),
              Expanded(child: chips[1]),
              const SizedBox(width: 8),
              Expanded(child: chips[2]),
            ],
          );
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              chips[0],
              const SizedBox(width: 8),
              chips[1],
              const SizedBox(width: 8),
              chips[2],
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryChip({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.14 : 0.09),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.16)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 7),
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppTypography.labelMedium(
                color: AppColors.textSecondary(isDark),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pembagian Binaan',
          style: AppTypography.displayMedium(isDark: isDark),
        ),
        const SizedBox(height: 4),
        Text(
          'Kelompok mentor, jumlah binaan, dan santri yang belum ditugaskan.',
          style: AppTypography.bodySmall(isDark: isDark),
        ),
      ],
    );
  }

  Widget _buildSearchBar(bool isDark, Color accentColor) {
    return SizedBox(
      height: 46,
      child: TextField(
        controller: _searchController,
        textInputAction: TextInputAction.search,
        onChanged: (value) {
          setState(() => _searchQuery = value.trim().toLowerCase());
        },
        style: AppTypography.bodyMedium(isDark: isDark),
        decoration: InputDecoration(
          hintText: 'Cari mentor atau santri...',
          hintStyle: AppTypography.bodyMedium(
            color: AppColors.textTertiary(isDark),
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: AppColors.textTertiary(isDark),
            size: 20,
          ),
          filled: true,
          fillColor: AppColors.surfaceControl(isDark),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppColors.border(isDark)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppColors.border(isDark)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: accentColor, width: 1.4),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterAndSortControls(bool isDark, Color accentColor) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final filter in _BinaanFilter.values)
          _buildFilterChip(filter, isDark, accentColor),
        _buildSortMenuChip(isDark, accentColor),
      ],
    );
  }

  Widget _buildFilterChip(
    _BinaanFilter filter,
    bool isDark,
    Color accentColor,
  ) {
    final selected = _filter == filter;
    final color =
        filter == _BinaanFilter.belumDibina && selected
            ? Colors.orangeAccent
            : accentColor;

    return FilterChip(
      selected: selected,
      showCheckmark: false,
      onSelected: (_) {
        setState(() {
          _filter = filter;
          if (filter == _BinaanFilter.belumDibina) {
            _expandedGroupKeys.add('__unassigned__');
          }
        });
      },
      avatar: Icon(
        filter.icon,
        size: 15,
        color: selected ? color : AppColors.textTertiary(isDark),
      ),
      label: Text(filter.label),
      labelStyle: GoogleFonts.plusJakartaSans(
        fontSize: 11,
        fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
        color: selected ? color : AppColors.textSecondary(isDark),
      ),
      backgroundColor: AppColors.surfaceControl(isDark),
      selectedColor: color.withValues(alpha: isDark ? 0.16 : 0.1),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color:
              selected
                  ? color.withValues(alpha: 0.34)
                  : AppColors.border(isDark),
        ),
      ),
    );
  }

  Widget _buildSortMenuChip(bool isDark, Color accentColor) {
    final sortLabel = _sort == _BinaanSort.nama ? 'Nama' : 'Jumlah';
    return Builder(
      builder:
          (chipContext) => Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () async {
                final renderBox = chipContext.findRenderObject() as RenderBox?;
                final overlay =
                    Overlay.of(context).context.findRenderObject()
                        as RenderBox?;
                if (renderBox == null || overlay == null) return;

                final offset = renderBox.localToGlobal(
                  Offset.zero,
                  ancestor: overlay,
                );
                const menuHeightEstimate = 108.0;
                final spaceBelow =
                    overlay.size.height - (offset.dy + renderBox.size.height);
                final menuTop =
                    spaceBelow < menuHeightEstimate + 24
                        ? (offset.dy - menuHeightEstimate - 6).clamp(
                          8.0,
                          overlay.size.height - menuHeightEstimate,
                        )
                        : offset.dy + renderBox.size.height + 6;
                final selectedSort = await showMenu<_BinaanSort>(
                  context: context,
                  position: RelativeRect.fromRect(
                    Rect.fromLTWH(offset.dx, menuTop, renderBox.size.width, 0),
                    Offset.zero & overlay.size,
                  ),
                  color: AppColors.surfaceControl(isDark),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: AppColors.border(isDark)),
                  ),
                  items: [
                    PopupMenuItem(
                      value: _BinaanSort.nama,
                      child: _buildSortMenuItem(
                        Icons.sort_by_alpha_rounded,
                        'Nama',
                        _sort == _BinaanSort.nama,
                        accentColor,
                      ),
                    ),
                    PopupMenuItem(
                      value: _BinaanSort.jumlah,
                      child: _buildSortMenuItem(
                        Icons.format_list_numbered_rounded,
                        'Jumlah',
                        _sort == _BinaanSort.jumlah,
                        accentColor,
                      ),
                    ),
                  ],
                );
                if (!mounted || selectedSort == null) return;
                setState(() => _sort = selectedSort);
              },
              child: Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceControl(isDark),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border(isDark)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.swap_vert_rounded, size: 15, color: accentColor),
                    const SizedBox(width: 6),
                    Text(
                      'Urut: $sortLabel',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: accentColor,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 16,
                      color: accentColor,
                    ),
                  ],
                ),
              ),
            ),
          ),
    );
  }

  Widget _buildSortMenuItem(
    IconData icon,
    String label,
    bool selected,
    Color accentColor,
  ) {
    return Row(
      children: [
        Icon(icon, size: 18, color: selected ? accentColor : null),
        const SizedBox(width: 10),
        Expanded(child: Text(label)),
        if (selected) Icon(Icons.check_rounded, size: 18, color: accentColor),
      ],
    );
  }

  Widget _buildMentorAssignmentCard(
    BuildContext context,
    _MentorAssignmentGroup group, {
    required int maxCount,
    required bool isDark,
    required Color accentColor,
  }) {
    final groupColor = group.isUnassigned ? Colors.orangeAccent : accentColor;
    final isExpanded = _expandedGroupKeys.contains(group.key);
    final progress =
        group.isUnassigned || maxCount == 0
            ? 0.0
            : (group.totalSantriCount / maxCount).clamp(0.04, 1.0);
    final mentorGender = SolariumAvatarGenderParser.fromValue(
      group.mentor?.personalia['gender'],
    );

    return SolariumCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.zero,
      borderRadius: 20,
      enableBlur: false,
      glassVariant: SolariumGlassVariant.panel,
      useRepaintBoundary: true,
      child: Column(
        children: [
          InkWell(
            onTap: () => _toggleGroup(group.key),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      if (group.isUnassigned)
                        _buildUnassignedAvatar(groupColor, isDark)
                      else
                        SolariumAvatar(
                          size: 44,
                          name: group.title,
                          isDark: isDark,
                          accentColor: groupColor,
                          role: SolariumAvatarRole.mentor,
                          gender: mentorGender,
                        ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              group.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary(isDark),
                                height: 1.18,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              group.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelMedium(
                                color: groupColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      _buildCountChip(
                        group.totalSantriCount,
                        groupColor,
                        isDark,
                      ),
                      const SizedBox(width: 6),
                      AnimatedRotation(
                        turns: isExpanded ? 0.25 : 0,
                        duration: const Duration(milliseconds: 160),
                        curve: Curves.easeOutCubic,
                        child: Icon(
                          Icons.chevron_right_rounded,
                          size: 24,
                          color: AppColors.textTertiary(isDark),
                        ),
                      ),
                    ],
                  ),
                  if (!group.isUnassigned) ...[
                    const SizedBox(height: 12),
                    _buildCapacityIndicator(progress, groupColor, isDark),
                  ],
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            child:
                isExpanded
                    ? _buildExpandedSantriList(
                      context,
                      group,
                      isDark,
                      accentColor,
                    )
                    : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildUnassignedAvatar(Color color, bool isDark) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.14 : 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.person_off_rounded, color: color, size: 22),
    );
  }

  Widget _buildCountChip(int count, Color color, bool isDark) {
    return Container(
      constraints: const BoxConstraints(minWidth: 66),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.14 : 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$count Santri',
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
    );
  }

  Widget _buildCapacityIndicator(double progress, Color color, bool isDark) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Container(
        height: 5,
        width: double.infinity,
        color:
            isDark
                ? AppColors.borderSubtle(true)
                : Colors.black.withValues(alpha: 0.04),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: progress,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.7 : 0.85),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpandedSantriList(
    BuildContext context,
    _MentorAssignmentGroup group,
    bool isDark,
    Color accentColor,
  ) {
    if (group.santris.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceControl(isDark),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSubtle(isDark)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.inbox_rounded,
                size: 18,
                color: AppColors.textTertiary(isDark),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  group.isUnassigned
                      ? 'Tidak ada santri tanpa pembimbing.'
                      : 'Belum ada santri binaan.',
                  style: AppTypography.bodySmall(isDark: isDark),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Column(
        children: [
          for (var index = 0; index < group.santris.length; index++)
            _buildAssignedSantriRow(
              context,
              group.santris[index],
              isDark,
              accentColor,
              index,
            ),
        ],
      ),
    );
  }

  Widget _buildAssignedSantriRow(
    BuildContext context,
    SantriModel santri,
    bool isDark,
    Color accentColor,
    int index,
  ) {
    final target =
        santri.progressList.isEmpty
            ? 'Target belum diatur'
            : 'Target ${santri.progressList.first.surahName}';
    final gender = SolariumAvatarGenderParser.fromValue(
      santri.personalia['gender'],
    );

    Widget row = Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceControl(isDark),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle(isDark)),
      ),
      child: InkWell(
        onTap: () => _showTransferMentorSheet(context, santri),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 9, 6, 9),
          child: Row(
            children: [
              SolariumAvatar(
                size: 36,
                name: santri.name,
                photoUrl: santri.photoUrl,
                isDark: isDark,
                accentColor: accentColor,
                role: SolariumAvatarRole.santri,
                gender: gender,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildHighlightedName(santri.name, isDark, accentColor),
                    const SizedBox(height: 3),
                    Text(
                      '${santri.id} - $target - Aktif',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary(isDark),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Transfer mentor',
                onPressed: () => _showTransferMentorSheet(context, santri),
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                padding: EdgeInsets.zero,
                icon: Icon(
                  Icons.swap_horiz_rounded,
                  size: 18,
                  color: accentColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (index > 10) return row;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 120 + (index * 18)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 10),
            child: child,
          ),
        );
      },
      child: row,
    );
  }

  Widget _buildHighlightedName(String name, bool isDark, Color accentColor) {
    final baseStyle = GoogleFonts.plusJakartaSans(
      fontSize: 13.5,
      fontWeight: FontWeight.w800,
      color: AppColors.textPrimary(isDark),
    );
    if (_searchQuery.isEmpty) {
      return Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: baseStyle,
      );
    }

    final lowerName = name.toLowerCase();
    final matchIndex = lowerName.indexOf(_searchQuery);
    if (matchIndex < 0) {
      return Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: baseStyle,
      );
    }

    final matchEnd = matchIndex + _searchQuery.length;
    return RichText(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: baseStyle,
        children: [
          if (matchIndex > 0) TextSpan(text: name.substring(0, matchIndex)),
          TextSpan(
            text: name.substring(matchIndex, matchEnd),
            style: baseStyle.copyWith(color: accentColor),
          ),
          if (matchEnd < name.length) TextSpan(text: name.substring(matchEnd)),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    bool isDark,
    Color accentColor, {
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surfaceControl(isDark),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSubtle(isDark)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 36, color: accentColor),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.titleSmall(isDark: isDark),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall(isDark: isDark),
          ),
        ],
      ),
    );
  }

  List<_MentorAssignmentGroup> _buildAssignmentGroups(AdminLoaded state) {
    final q = _searchQuery;
    final unassignedOnlyQuery = _isUnassignedQuery(q);
    final mentorById = {
      for (final mentor in state.allMentors) mentor.id: mentor,
    };
    final mentorNamesById = {
      for (final mentor in state.allMentors) mentor.id: mentor.name,
    };
    final mentorCodesById = {
      for (final mentor in state.allMentors)
        mentor.id: _mentorDisplayCode(mentor),
    };
    final santrisByMentor = <String, List<SantriModel>>{
      for (final mentor in state.allMentors) mentor.id: <SantriModel>[],
    };
    final unassigned = <SantriModel>[];

    for (final santri in state.santris) {
      final mentorId = santri.mentorId;
      if (mentorId != null && mentorById.containsKey(mentorId)) {
        santrisByMentor[mentorId]!.add(santri);
      } else {
        unassigned.add(santri);
      }
    }

    for (final list in santrisByMentor.values) {
      list.sort(_sortSantriByNameThenId);
    }
    unassigned.sort(_sortSantriByNameThenId);

    final mentorGroups = <_MentorAssignmentGroup>[];
    if (_filter != _BinaanFilter.belumDibina && !unassignedOnlyQuery) {
      for (final mentor in state.allMentors) {
        final allSantris = santrisByMentor[mentor.id] ?? const <SantriModel>[];
        if (_filter == _BinaanFilter.adaBinaan && allSantris.isEmpty) {
          continue;
        }
        if (_filter == _BinaanFilter.kosong && allSantris.isNotEmpty) {
          continue;
        }

        final mentorMatches = _matchesMentor(mentor, q);
        final visibleSantris =
            q.isEmpty || mentorMatches
                ? allSantris
                : allSantris
                    .where(
                      (santri) => _matchesSantri(
                        santri,
                        q,
                        mentorNamesById,
                        mentorCodesById,
                      ),
                    )
                    .toList();

        if (q.isNotEmpty && !mentorMatches && visibleSantris.isEmpty) {
          continue;
        }

        mentorGroups.add(
          _MentorAssignmentGroup(
            mentor: mentor,
            santris: visibleSantris,
            totalSantriCount: allSantris.length,
          ),
        );
      }
    }

    mentorGroups.sort((a, b) {
      if (_sort == _BinaanSort.jumlah) {
        final countCompare = b.totalSantriCount.compareTo(a.totalSantriCount);
        if (countCompare != 0) return countCompare;
      }
      final nameCompare = a.title.toLowerCase().compareTo(
        b.title.toLowerCase(),
      );
      if (nameCompare != 0) return nameCompare;
      return a.key.compareTo(b.key);
    });

    final unassignedVisible =
        q.isEmpty
            ? unassigned
            : unassigned
                .where(
                  (santri) => _matchesSantri(
                    santri,
                    q,
                    mentorNamesById,
                    mentorCodesById,
                  ),
                )
                .toList();
    final shouldShowUnassigned =
        unassignedOnlyQuery ||
        _filter == _BinaanFilter.belumDibina ||
        (_filter == _BinaanFilter.semua && unassignedVisible.isNotEmpty);

    if (!shouldShowUnassigned) return mentorGroups;

    final unassignedGroup = _MentorAssignmentGroup(
      mentor: null,
      santris: unassignedVisible,
      totalSantriCount: unassigned.length,
      isUnassigned: true,
    );

    if (_filter == _BinaanFilter.belumDibina || unassignedOnlyQuery) {
      return [unassignedGroup];
    }

    return [unassignedGroup, ...mentorGroups];
  }

  int _countUnassigned(AdminLoaded state) {
    final mentorIds = state.allMentors.map((mentor) => mentor.id).toSet();
    return state.santris
        .where(
          (santri) =>
              santri.mentorId == null || !mentorIds.contains(santri.mentorId),
        )
        .length;
  }

  int _sortSantriByNameThenId(SantriModel a, SantriModel b) {
    final nameCompare = a.name.toLowerCase().compareTo(b.name.toLowerCase());
    if (nameCompare != 0) return nameCompare;
    return a.id.compareTo(b.id);
  }

  bool _matchesMentor(UserModel mentor, String q) {
    return SantriSearchIndex.matchesMentor(mentor, q);
  }

  bool _matchesSantri(
    SantriModel santri,
    String q,
    Map<String, String> mentorNamesById,
    Map<String, String> mentorCodesById,
  ) {
    return SantriSearchIndex.matchesSantri(
      santri,
      q,
      mentorNamesById: mentorNamesById,
      mentorCodesById: mentorCodesById,
    );
  }

  bool _isUnassignedQuery(String q) {
    return SantriSearchIndex.isUnassignedQuery(q);
  }

  void _toggleGroup(String key) {
    setState(() {
      if (_expandedGroupKeys.contains(key)) {
        _expandedGroupKeys.remove(key);
      } else {
        _expandedGroupKeys.add(key);
      }
    });
  }

  void _showTransferMentorSheet(BuildContext context, SantriModel santri) {
    AppPopup.sheet(
      context,
      enableDrag: false,
      builder: (_) => _TransferMentorSheet(santri: santri),
    );
  }
}

class _TransferMentorSheet extends StatefulWidget {
  final SantriModel santri;
  const _TransferMentorSheet({required this.santri});

  @override
  State<_TransferMentorSheet> createState() => _TransferMentorSheetState();
}

class _TransferMentorSheetState extends State<_TransferMentorSheet> {
  String _searchQuery = '';
  String _genderFilter = 'Semua';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = theme.colorScheme.primary;

    return SolariumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(24),
      borderRadius: 30,
      enableBlur: true,
      blurSigma: 18,
      glassVariant: SolariumGlassVariant.modal,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border(isDark),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Transfer Mentor',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: accentColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pilih pembimbing untuk ${widget.santri.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        color: isDark ? Colors.white60 : Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(
                  Icons.close_rounded,
                  color: isDark ? Colors.white38 : Colors.black38,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.surfaceControl(isDark),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border(isDark)),
            ),
            child: TextField(
              onChanged:
                  (v) => setState(
                    () => _searchQuery = SantriSearchIndex.normalize(v),
                  ),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: AppColors.textPrimary(isDark),
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: 'Cari nama mentor...',
                hintStyle: GoogleFonts.plusJakartaSans(
                  color:
                      isDark
                          ? Colors.white.withValues(alpha: 0.24)
                          : Colors.black.withValues(alpha: 0.24),
                  fontSize: 14,
                ),
                border: InputBorder.none,
                icon: Icon(
                  Icons.search_rounded,
                  size: 18,
                  color: accentColor.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildFilterChip('Semua', Icons.grid_view_rounded, accentColor),
              _buildFilterChip('Ustadz', Icons.male_rounded, accentColor),
              _buildFilterChip('Ustadzah', Icons.female_rounded, accentColor),
            ],
          ),
          const SizedBox(height: 20),
          BlocBuilder<AdminCubit, AdminState>(
            builder: (context, state) {
              if (state is AdminLoaded) {
                final loadCounts = <String, int>{
                  for (final mentor in state.allMentors) mentor.id: 0,
                };
                for (final santri in state.santris) {
                  final mentorId = santri.mentorId;
                  if (mentorId != null && loadCounts.containsKey(mentorId)) {
                    loadCounts[mentorId] = (loadCounts[mentorId] ?? 0) + 1;
                  }
                }

                final mentors =
                    state.allMentors.where((m) {
                        final matchesSearch = SantriSearchIndex.matchesMentor(
                          m,
                          _searchQuery,
                        );
                        final gender = m.personalia['gender'];
                        bool matchesGender = true;
                        if (_genderFilter == 'Ustadz') {
                          matchesGender = gender == 'L';
                        }
                        if (_genderFilter == 'Ustadzah') {
                          matchesGender = gender == 'P';
                        }

                        return matchesSearch && matchesGender;
                      }).toList()
                      ..sort((a, b) {
                        if (widget.santri.mentorId == a.id) return -1;
                        if (widget.santri.mentorId == b.id) return 1;
                        final countCompare = (loadCounts[a.id] ?? 0).compareTo(
                          loadCounts[b.id] ?? 0,
                        );
                        if (countCompare != 0) return countCompare;
                        return a.name.toLowerCase().compareTo(
                          b.name.toLowerCase(),
                        );
                      });

                if (mentors.isEmpty && _searchQuery.isNotEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Column(
                        children: [
                          Icon(
                            Icons.person_search_rounded,
                            size: 48,
                            color:
                                isDark
                                    ? Colors.white.withValues(alpha: 0.1)
                                    : Colors.black.withValues(alpha: 0.1),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Mentor tidak ditemukan',
                            style: GoogleFonts.plusJakartaSans(
                              color:
                                  isDark
                                      ? Colors.white.withValues(alpha: 0.24)
                                      : Colors.black.withValues(alpha: 0.24),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight:
                        MediaQueryData.fromView(View.of(context)).size.height *
                        0.4,
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: mentors.length + (_searchQuery.isEmpty ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (_searchQuery.isEmpty && index == mentors.length) {
                        return _buildMentorOption(
                          context,
                          mentor: null,
                          name: 'Lepas Pembinaan',
                          mentorId: null,
                          loadCount: 0,
                          isSelected: widget.santri.mentorId == null,
                          isDark: isDark,
                          accentColor: accentColor,
                          isDestructive: true,
                        );
                      }
                      final m = mentors[index];
                      final loadCount = loadCounts[m.id] ?? 0;

                      return _buildMentorOption(
                        context,
                        mentor: m,
                        name: m.name,
                        mentorId: m.id,
                        loadCount: loadCount,
                        isSelected: widget.santri.mentorId == m.id,
                        isDark: isDark,
                        accentColor: accentColor,
                      );
                    },
                  ),
                );
              }
              return const SizedBox();
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, IconData icon, Color accentColor) {
    final isSelected = _genderFilter == label;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textSecondary(isDark),
          ),
        ),
        avatar: Icon(
          icon,
          size: 14,
          color: isSelected ? Colors.white : AppColors.textTertiary(isDark),
        ),
        selected: isSelected,
        onSelected: (v) => setState(() => _genderFilter = label),
        backgroundColor: AppColors.surfaceControl(isDark),
        selectedColor: accentColor,
        checkmarkColor: Colors.white,
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: isSelected ? accentColor : AppColors.border(isDark),
          ),
        ),
      ),
    );
  }

  Widget _buildMentorOption(
    BuildContext context, {
    required UserModel? mentor,
    required String name,
    required String? mentorId,
    required int loadCount,
    required bool isSelected,
    required bool isDark,
    required Color accentColor,
    bool isDestructive = false,
  }) {
    final optionColor =
        isSelected
            ? accentColor
            : (isDestructive
                ? Colors.redAccent
                : (isDark ? Colors.white38 : Colors.black38));

    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: InkWell(
        onTap: () {
          final cubit = context.read<AdminCubit>();
          cubit.assignSantri(widget.santri.id, mentorId);
          context.read<NotificationCubit>().addNotification(
            type: 'assignment',
            title:
                mentorId == null
                    ? 'Santri Dilepas dari Pembimbing'
                    : 'Santri Dipindahkan Pembimbing',
            body:
                mentorId == null
                    ? '${widget.santri.name} kini belum memiliki pembimbing.'
                    : '${widget.santri.name} dipindahkan ke $name.',
          );
          HapticFeedback.mediumImpact();
          SolariumToast.showSuccess(
            context,
            'Mentor berhasil dipindahkan',
            fromTop: true,
          );
          Navigator.pop(context);
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? accentColor.withValues(alpha: 0.08)
                    : AppColors.surfaceControl(isDark),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color:
                  isSelected
                      ? accentColor.withValues(alpha: 0.2)
                      : AppColors.borderSubtle(isDark),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: optionColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child:
                    mentor == null
                        ? Icon(
                          isSelected
                              ? Icons.check_rounded
                              : Icons.person_remove_alt_1_rounded,
                          color: optionColor,
                          size: 18,
                        )
                        : SolariumAvatar(
                          size: 34,
                          name: mentor.name,
                          isDark: isDark,
                          accentColor: accentColor,
                          role: SolariumAvatarRole.mentor,
                          gender: SolariumAvatarGenderParser.fromValue(
                            mentor.personalia['gender'],
                          ),
                        ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.plusJakartaSans(
                        color:
                            isDestructive
                                ? Colors.redAccent
                                : (isDark ? Colors.white : Colors.black87),
                        fontWeight:
                            isSelected ? FontWeight.w800 : FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    if (!isDestructive)
                      Text(
                        '${_mentorDisplayId(mentor!)} - $loadCount santri dibina',
                        style: GoogleFonts.plusJakartaSans(
                          color: AppColors.textSecondary(isDark),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(Icons.verified_rounded, color: accentColor, size: 16),
            ],
          ),
        ),
      ),
    );
  }

  String _mentorDisplayId(UserModel mentor) {
    return _mentorDisplayCode(mentor);
  }
}
