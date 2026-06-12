import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_debounce/easy_debounce.dart';

import 'package:smartsantren/core/theme/app_colors.dart';
import 'package:smartsantren/core/theme/app_typography.dart';
import 'package:smartsantren/core/widgets/solarium_avatar.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';
import 'package:smartsantren/core/widgets/solarium_route.dart';
import 'package:smartsantren/core/widgets/solarium_state_widgets.dart';

import 'package:smartsantren/features/auth/data/models/user_model.dart';
import 'package:smartsantren/features/admin/presentation/cubit/admin_cubit.dart';
import 'package:smartsantren/features/admin/presentation/widgets/admin_ui_tokens.dart';
import 'package:smartsantren/features/admin/presentation/widgets/mentor_list_item.dart';
import 'package:smartsantren/features/admin/presentation/widgets/mentor_biodata_dialog.dart';
import 'package:smartsantren/features/admin/presentation/pages/edit_mentor_screen.dart';
import 'package:smartsantren/features/admin/presentation/pages/santri_management_screen.dart';
import 'package:smartsantren/features/admin/presentation/widgets/admin_common_widgets.dart';
import 'package:smartsantren/features/mentor/domain/entities/directory_models.dart';
import 'package:smartsantren/features/notifications/presentation/cubit/notification_cubit.dart';

/// Admin Mentor-related slivers — extracted from admin_dashboard_page.dart.
///
/// Contains:
/// - [buildAdminDirektoriMentorSlivers] — mentor directory list/grid
/// - [buildAdminSantriBinaanSlivers] — santri binaan management
/// - [buildAdminMonitoringMentorSlivers] — mentor assignment monitoring
/// - [buildAdminMentorFilterHeader] — search & filter row for mentor tab

List<Widget> buildAdminDirektoriMentorSlivers({
  required BuildContext context,
  required AdminLoaded state,
  required bool isDark,
  required Color accentColor,
  required bool isDesktop,
  required ValueChanged<String> onMenuSelected,
  required TextEditingController searchController,
}) {
  final directory = state.mentorDirectory;
  final mentors = directory.items;

  return [
    SliverPadding(
      padding: EdgeInsets.fromLTRB(
        isDesktop ? 32 : 16,
        isDesktop ? 16 : 10,
        isDesktop ? 32 : 16,
        isDesktop ? 12 : 6,
      ),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filter & Search Row
            _MentorFilterHeader(
              state: state,
              isDark: isDark,
              accentColor: accentColor,
              searchController: searchController,
            ),
            SizedBox(height: isDesktop ? 24 : 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Direktori Mentor',
                        style:
                            isDesktop
                                ? AppTypography.displayLarge(isDark: isDark)
                                : AppTypography.displayMedium(isDark: isDark),
                      ),
                      if (isDesktop) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Kelola profil dan penugasan mentor secara komprehensif.',
                          style: AppTypography.bodySmall(isDark: isDark),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              directory.totalCount == 0
                                  ? 'Belum ada mentor'
                                  : 'Menampilkan ${mentors.length} dari ${directory.totalCount} mentor',
                              style: AppTypography.labelMedium(isDark: isDark),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _MentorSortChip(
                            sortAscending: state.sortAscending,
                            isDark: isDark,
                            accentColor: accentColor,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
    if (directory.isInitialLoading && mentors.isEmpty)
      SliverPadding(
        padding: const EdgeInsets.symmetric(vertical: 56),
        sliver: SliverToBoxAdapter(
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2.6,
              color: accentColor,
            ),
          ),
        ),
      )
    else if (directory.error != null && mentors.isEmpty)
      SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.wifi_off_rounded, size: 48, color: accentColor),
                const SizedBox(height: 16),
                Text(
                  'Gagal memuat direktori mentor',
                  textAlign: TextAlign.center,
                  style: AppTypography.titleSmall(isDark: isDark),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed:
                      () => context.read<AdminCubit>().refreshMentorDirectory(),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
      )
    else if (mentors.isEmpty)
      const SolariumSliverEmptyState(
        icon: Icons.groups_rounded,
        title: 'Belum ada mentor terdaftar',
        subtitle:
            'Daftar mentor akan muncul di sini setelah admin menambahkan akun baru.',
      )
    else if (isDesktop)
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(32, 8, 32, 24),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisExtent: 124,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          delegate: SliverChildBuilderDelegate((context, index) {
            final m = mentors[index];
            return MentorListItem(
              mentor: m.toLightUserModel(),
              santriCount: m.santriCount,
              isDark: isDark,
              accentColor: accentColor,
              isCompact: true,
              useSlidable: true,
              onEdit:
                  () => _openEditMentorById(context, m.id, accentColor, isDark),
              onTap:
                  () => _openMentorDetailById(
                    context,
                    m.id,
                    m.santriCount,
                    isDark,
                    accentColor,
                  ),
              onDelete: () => _deleteMentor(context, m),
            );
          }, childCount: mentors.length),
        ),
      )
    else
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        sliver: SliverList.separated(
          itemCount: mentors.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final m = mentors[index];
            return SizedBox(
              height: 68,
              child: MentorListItem(
                mentor: m.toLightUserModel(),
                santriCount: m.santriCount,
                isDark: isDark,
                accentColor: accentColor,
                isCompact: true,
                useSlidable: false,
                onEdit:
                    () =>
                        _openEditMentorById(context, m.id, accentColor, isDark),
                onTap:
                    () => _openMentorDetailById(
                      context,
                      m.id,
                      m.santriCount,
                      isDark,
                      accentColor,
                    ),
                onDelete: () => _deleteMentor(context, m),
              ),
            );
          },
        ),
      ),
    _MentorDirectoryFooter(
      directory: directory,
      isDark: isDark,
      accentColor: accentColor,
      bottomPadding: isDesktop ? 32 : 110,
    ),
  ];
}

class _MentorDirectoryFooter extends StatelessWidget {
  final DirectoryViewState<MentorDirectoryItem> directory;
  final bool isDark;
  final Color accentColor;
  final double bottomPadding;

  const _MentorDirectoryFooter({
    required this.directory,
    required this.isDark,
    required this.accentColor,
    required this.bottomPadding,
  });

  @override
  Widget build(BuildContext context) {
    if (directory.isLoadingMore) {
      return SliverPadding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPadding),
        sliver: SliverToBoxAdapter(
          child: Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: accentColor,
              ),
            ),
          ),
        ),
      );
    }

    if (directory.error != null && directory.items.isNotEmpty) {
      return SliverPadding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPadding),
        sliver: SliverToBoxAdapter(
          child: Center(
            child: OutlinedButton.icon(
              onPressed:
                  () => context.read<AdminCubit>().loadMoreMentorDirectory(),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Coba Lagi'),
              style: OutlinedButton.styleFrom(foregroundColor: accentColor),
            ),
          ),
        ),
      );
    }

    if (!directory.hasMore && directory.items.isNotEmpty) {
      return SliverPadding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPadding),
        sliver: SliverToBoxAdapter(
          child: Center(
            child: Text(
              'Semua mentor sudah ditampilkan',
              style: AppTypography.labelSmall(
                color: AppColors.textTertiary(isDark),
              ),
            ),
          ),
        ),
      );
    }

    return const SliverToBoxAdapter(child: SizedBox.shrink());
  }
}

List<Widget> buildAdminSantriBinaanSlivers({
  required BuildContext context,
  required bool isDark,
  required Color accentColor,
  required ValueChanged<String> onMenuSelected,
}) {
  return [
    SliverPadding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => onMenuSelected('Direktori Mentor'),
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.textSecondary(isDark),
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 12),
                Text(
                  'Santri Binaan',
                  style: AppTypography.displayMedium(isDark: isDark),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Kelola penugasan dan monitoring santri binaan.',
              style: AppTypography.bodySmall(isDark: isDark),
            ),
          ],
        ),
      ),
    ),
    const SliverToBoxAdapter(child: SantriManagementScreen()),
  ];
}

List<Widget> buildAdminMonitoringMentorSlivers({
  required BuildContext context,
  required AdminLoaded state,
  required bool isDark,
  required Color accentColor,
  required bool isDesktop,
  required ValueChanged<String> onMenuSelected,
}) {
  final mentorIds = state.allMentors.map((mentor) => mentor.id).toSet();
  final santriCountByMentor = <String, int>{};
  for (final santri in state.santris) {
    final mentorId = santri.mentorId;
    if (mentorId == null || !mentorIds.contains(mentorId)) continue;
    santriCountByMentor[mentorId] = (santriCountByMentor[mentorId] ?? 0) + 1;
  }
  final mentors =
      state.allMentors
          .map(
            (mentor) => MentorDirectoryItem.fromUser(
              mentor,
              santriCount: santriCountByMentor[mentor.id] ?? 0,
            ),
          )
          .toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  final unassignedCount =
      state.santris
          .where(
            (santri) =>
                santri.mentorId == null || !mentorIds.contains(santri.mentorId),
          )
          .length;
  final emptyMentorCount =
      mentors.where((mentor) => mentor.santriCount == 0).length;
  final balanceNeededCount =
      mentors.where((mentor) => mentor.santriCount >= 30).length;

  return [
    SliverPadding(
      padding: const EdgeInsets.all(24),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => onMenuSelected('Direktori Mentor'),
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.textSecondary(isDark),
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Monitoring Binaan',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.displayMedium(isDark: isDark),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Pantau pemerataan dan kebutuhan pendampingan santri.',
              style: AppTypography.bodySmall(isDark: isDark),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _monitoringSummaryChip(
                  icon: Icons.assignment_late_rounded,
                  label: 'Belum Dibina',
                  value: '$unassignedCount',
                  color: accentColor,
                  isDark: isDark,
                ),
                _monitoringSummaryChip(
                  icon: Icons.person_add_disabled_rounded,
                  label: 'Mentor Kosong',
                  value: '$emptyMentorCount',
                  color: Colors.blueGrey,
                  isDark: isDark,
                ),
                _monitoringSummaryChip(
                  icon: Icons.balance_rounded,
                  label: 'Perlu Penyeimbangan',
                  value: '$balanceNeededCount',
                  color: Colors.orangeAccent,
                  isDark: isDark,
                ),
              ],
            ),
          ],
        ),
      ),
    ),
    if (mentors.isEmpty)
      const SolariumSliverEmptyState(
        icon: Icons.insights_rounded,
        title: 'Belum ada data monitoring binaan',
        subtitle: 'Distribusi binaan akan muncul setelah data mentor tersedia.',
      )
    else ...[
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
        sliver: SliverToBoxAdapter(
          child: _monitoringFollowUpPanel(
            unassignedCount: unassignedCount,
            emptyMentorCount: emptyMentorCount,
            balanceNeededCount: balanceNeededCount,
            isDark: isDark,
            accentColor: accentColor,
            onManageBinaan: () => onMenuSelected('Santri Binaan'),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
        sliver: SliverToBoxAdapter(
          child: Text(
            'Distribusi Binaan',
            style: AppTypography.titleSmall(isDark: isDark),
          ),
        ),
      ),
      SliverPadding(
        padding: EdgeInsets.fromLTRB(24, 0, 24, isDesktop ? 32 : 120),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final mentor = mentors[index];
            final status = _mentorMonitoringStatus(mentor.santriCount);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SolariumCard(
                margin: EdgeInsets.zero,
                padding: const EdgeInsets.all(18),
                enableBlur: false,
                glassVariant: SolariumGlassVariant.panel,
                borderRadius: 22,
                child: Row(
                  children: [
                    SolariumAvatar(
                      size: 44,
                      name: mentor.name,
                      isDark: isDark,
                      accentColor: accentColor,
                      role: SolariumAvatarRole.mentor,
                      gender: SolariumAvatarGenderParser.fromValue(
                        mentor.gender,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mentor.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleSmall(isDark: isDark),
                          ),
                          const SizedBox(height: 5),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _infoChip(
                                Icons.groups_rounded,
                                '${mentor.santriCount} Santri',
                                accentColor,
                              ),
                              _infoChip(
                                status.icon,
                                status.label,
                                status.color,
                              ),
                              _infoChip(
                                Icons.check_circle_outline_rounded,
                                'Aktif',
                                Colors.green,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Ringkasan Binaan',
                      onPressed:
                          () => _showRingkasanBinaanDialog(
                            context,
                            mentor,
                            isDark,
                            accentColor,
                            () => onMenuSelected('Santri Binaan'),
                          ),
                      icon: Icon(
                        Icons.summarize_rounded,
                        color: AppColors.textSecondary(isDark),
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }, childCount: mentors.length),
        ),
      ),
    ],
  ];
}

class _MonitoringStatus {
  final String label;
  final IconData icon;
  final Color color;

  const _MonitoringStatus(this.label, this.icon, this.color);
}

_MonitoringStatus _mentorMonitoringStatus(int santriCount) {
  if (santriCount == 0) {
    return const _MonitoringStatus(
      'Kosong',
      Icons.person_add_disabled_rounded,
      Colors.blueGrey,
    );
  }
  if (santriCount >= 30) {
    return const _MonitoringStatus(
      'Perlu Penyeimbangan',
      Icons.balance_rounded,
      Colors.orangeAccent,
    );
  }
  return const _MonitoringStatus(
    'Stabil',
    Icons.check_circle_outline_rounded,
    Colors.green,
  );
}

Widget _monitoringSummaryChip({
  required IconData icon,
  required String label,
  required String value,
  required Color color,
  required bool isDark,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: AppColors.surfaceControl(isDark),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.border(isDark)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Text(
          value,
          style: AppTypography.labelMedium(
            color: color,
          ).copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(width: 5),
        Text(label, style: AppTypography.labelMedium(isDark: isDark)),
      ],
    ),
  );
}

Widget _monitoringFollowUpPanel({
  required int unassignedCount,
  required int emptyMentorCount,
  required int balanceNeededCount,
  required bool isDark,
  required Color accentColor,
  required VoidCallback onManageBinaan,
}) {
  final hasFollowUp =
      unassignedCount > 0 || emptyMentorCount > 0 || balanceNeededCount > 0;
  final notes = <_MonitoringFollowUpNote>[
    if (unassignedCount > 0)
      _MonitoringFollowUpNote(
        Icons.assignment_late_rounded,
        '$unassignedCount santri belum memiliki pembimbing.',
        accentColor,
      ),
    if (emptyMentorCount > 0)
      _MonitoringFollowUpNote(
        Icons.person_add_disabled_rounded,
        '$emptyMentorCount mentor belum memiliki binaan.',
        Colors.blueGrey,
      ),
    if (balanceNeededCount > 0)
      _MonitoringFollowUpNote(
        Icons.balance_rounded,
        '$balanceNeededCount mentor perlu ditinjau beban binaannya.',
        Colors.orangeAccent,
      ),
    if (!hasFollowUp)
      _MonitoringFollowUpNote(
        Icons.check_circle_outline_rounded,
        'Pembagian binaan saat ini terlihat stabil.',
        Colors.green,
      ),
  ];

  return SolariumCard(
    margin: EdgeInsets.zero,
    padding: const EdgeInsets.all(18),
    enableBlur: false,
    glassVariant: SolariumGlassVariant.panel,
    borderRadius: 22,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.health_and_safety_rounded, color: accentColor, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Perlu Tindak Lanjut',
                style: AppTypography.titleSmall(isDark: isDark),
              ),
            ),
            TextButton.icon(
              onPressed: onManageBinaan,
              icon: const Icon(Icons.groups_rounded, size: 17),
              label: const Text('Kelola'),
              style: TextButton.styleFrom(foregroundColor: accentColor),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...notes.map(
          (note) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Icon(note.icon, size: 17, color: note.color),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    note.text,
                    style: AppTypography.bodySmall(isDark: isDark),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _MonitoringFollowUpNote {
  final IconData icon;
  final String text;
  final Color color;

  const _MonitoringFollowUpNote(this.icon, this.text, this.color);
}

// ─── Private Helper Widgets ────────────────────────────────────────────────

class _MentorFilterHeader extends StatelessWidget {
  final AdminLoaded state;
  final bool isDark;
  final Color accentColor;
  final TextEditingController searchController;

  const _MentorFilterHeader({
    required this.state,
    required this.isDark,
    required this.accentColor,
    required this.searchController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search Bar
        SizedBox(
          height: 44,
          child: TextField(
            controller: searchController,
            textInputAction: TextInputAction.search,
            onChanged: (val) {
              EasyDebounce.debounce(
                'admin-mentor-search',
                const Duration(milliseconds: 400),
                () => context.read<AdminCubit>().searchUsersAndSantris(val),
              );
            },
            style: AppTypography.bodyMedium(isDark: isDark),
            decoration: adminInputDecoration(
              context,
              hintText: 'Cari nama, ID mentor...',
              prefixIcon: Icons.search_rounded,
              accentColor: accentColor,
              fillColor: AppColors.surfaceControl(isDark),
              suffixIcon:
                  searchController.text.isNotEmpty
                      ? IconButton(
                        tooltip: 'Bersihkan pencarian',
                        icon: Icon(
                          Icons.clear_rounded,
                          size: 18,
                          color: isDark ? Colors.white38 : Colors.black38,
                        ),
                        onPressed: () {
                          EasyDebounce.cancel('admin-mentor-search');
                          searchController.clear();
                          context.read<AdminCubit>().searchUsersAndSantris('');
                        },
                      )
                      : null,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Semua', label: Text('Semua')),
              ButtonSegment(value: 'Laki-laki', label: Text('Laki-laki')),
              ButtonSegment(value: 'Perempuan', label: Text('Perempuan')),
            ],
            selected: {state.selectedGender},
            onSelectionChanged: (Set<String> newSelection) {
              context.read<AdminCubit>().setGenderFilter(newSelection.first);
            },
            style: SegmentedButton.styleFrom(
              backgroundColor: AppColors.surfaceControl(isDark),
              selectedBackgroundColor: accentColor,
              selectedForegroundColor: Colors.white,
              textStyle: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  AdminUiTokens.compactRadius,
                ),
              ),
              side: BorderSide(color: AppColors.border(isDark)),
            ),
          ),
        ),
      ],
    );
  }
}

class _MentorSortChip extends StatelessWidget {
  const _MentorSortChip({
    required this.sortAscending,
    required this.isDark,
    required this.accentColor,
  });

  final bool sortAscending;
  final bool isDark;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.read<AdminCubit>().toggleSortOrder(),
        borderRadius: BorderRadius.circular(AdminUiTokens.compactRadius),
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.surfaceControl(isDark),
            borderRadius: BorderRadius.circular(AdminUiTokens.compactRadius),
            border: Border.all(color: AppColors.border(isDark)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.swap_vert_rounded, size: 15, color: accentColor),
              const SizedBox(width: 6),
              Text(
                'Urut: ${sortAscending ? 'A-Z' : 'Z-A'}',
                style: AppTypography.labelMedium(
                  color: accentColor,
                ).copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _infoChip(IconData icon, String label, Color color) {
  return Container(
    constraints: const BoxConstraints(maxWidth: 178),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 11, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelSmall(color: color),
          ),
        ),
      ],
    ),
  );
}

void _openEditMentorScreen(
  BuildContext context,
  UserModel m,
  Color accentColor,
  bool isDark,
) {
  final fields = [
    AdminField(Icons.badge_outlined, 'ID / Kode Unik', m.id),
    AdminField(Icons.email_outlined, 'Email Mentor', m.email),
    AdminField(
      Icons.wc_outlined,
      'Jenis Kelamin',
      m.personalia['gender'] == 'P' ? 'Perempuan' : 'Laki-laki',
      key: 'gender',
    ),
    AdminField(
      Icons.chat_outlined,
      'WhatsApp',
      m.personalia['whatsapp'],
      key: 'whatsapp',
    ),
    AdminField(
      Icons.location_city_outlined,
      'Kabupaten/Kota',
      m.personalia['regency'],
      key: 'regency',
    ),
    AdminField(
      Icons.map_outlined,
      'Kecamatan',
      m.personalia['district'],
      key: 'district',
    ),
    AdminField(
      Icons.home_outlined,
      'Detail Alamat',
      m.personalia['address_detail'] ?? m.personalia['address'],
      key: 'address_detail',
    ),
    AdminField(
      Icons.psychology_outlined,
      'Bidang Keahlian',
      m.personalia['expertise'],
      key: 'expertise',
    ),
  ];

  pushSolariumPage(
    context,
    EditMentorScreen(
      name: m.name,
      accentColor: accentColor,
      isDark: isDark,
      fields: fields.where((f) => f.key.isNotEmpty).toList(),
      onSave: (updated) {
        context.read<AdminCubit>().updateUserPersonalia(m.id, updated);
        context.read<NotificationCubit>().addNotification(
          type: 'system',
          title: 'Data Mentor Diperbarui',
          body: 'Data ${m.name} diperbarui oleh admin.',
        );
      },
    ),
  );
}

void _openEditMentorById(
  BuildContext context,
  String mentorId,
  Color accentColor,
  bool isDark,
) async {
  final mentor = await context.read<AdminCubit>().repository.fetchMentorDetail(
    mentorId,
  );
  if (!context.mounted || mentor == null) return;
  _openEditMentorScreen(context, mentor, accentColor, isDark);
}

void _openMentorDetailById(
  BuildContext context,
  String mentorId,
  int santriCount,
  bool isDark,
  Color accentColor,
) async {
  final mentor = await context.read<AdminCubit>().repository.fetchMentorDetail(
    mentorId,
  );
  if (!context.mounted || mentor == null) return;
  MentorBiodataDialog.show(
    context,
    mentor,
    isDark,
    accentColor,
    santriCount: santriCount,
  );
}

void _deleteMentor(BuildContext context, MentorDirectoryItem mentor) {
  context.read<AdminCubit>().deleteUser(mentor.id);
  context.read<NotificationCubit>().addNotification(
    type: 'system',
    title: 'Mentor Dihapus',
    body:
        mentor.santriCount > 0
            ? '${mentor.name} dihapus. ${mentor.santriCount} santri binaan perlu ditugaskan ulang.'
            : '${mentor.name} dihapus dari direktori mentor.',
  );
}

void _showRingkasanBinaanDialog(
  BuildContext context,
  MentorDirectoryItem mentor,
  bool isDark,
  Color accentColor,
  VoidCallback onManageBinaan,
) {
  final assignedFuture = context
      .read<AdminCubit>()
      .repository
      .fetchAssignedSantris(mentor.id, const DirectoryQuery(limit: 30));

  showDialog(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.8),
    builder: (context) {
      return Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SolariumCard(
            padding: const EdgeInsets.all(24),
            enableBlur: true,
            blurSigma: 18,
            glassVariant: SolariumGlassVariant.modal,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.summarize_rounded, color: accentColor, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Ringkasan Binaan',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Binaan dari ${mentor.name}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 20),
                FutureBuilder<DirectoryPage<SantriDirectoryItem>>(
                  future: assignedFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: accentColor,
                          ),
                        ),
                      );
                    }

                    final items = snapshot.data?.items ?? const [];
                    if (items.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            'Belum ada santri binaan yang terdaftar.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              color: Colors.grey,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      );
                    }

                    return Column(
                      children: [
                        _aggregateInfoRow(
                          title: 'Total Binaan',
                          value: '${snapshot.data?.totalCount ?? items.length}',
                          icon: Icons.groups_rounded,
                          color: accentColor,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 12),
                        _aggregateInfoRow(
                          title: 'Contoh Target',
                          value: items.first.targetSurahName,
                          icon: Icons.flag_rounded,
                          color: accentColor,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 12),
                        _aggregateInfoRow(
                          title: 'Contoh Binaan',
                          value: items.first.name,
                          icon: Icons.person_rounded,
                          color: Colors.green,
                          isDark: isDark,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textSecondary(isDark),
                          side: BorderSide(color: AppColors.border(isDark)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          'Tutup',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          foregroundColor:
                              Theme.of(context).colorScheme.onPrimary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          onManageBinaan();
                        },
                        child: Text(
                          'Kelola Binaan',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Widget _aggregateInfoRow({
  required String title,
  required String value,
  required IconData icon,
  required Color color,
  required bool isDark,
}) {
  return Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color.withValues(alpha: isDark ? 0.08 : 0.04),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: color.withValues(alpha: isDark ? 0.15 : 0.1)),
    ),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  color: Colors.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
