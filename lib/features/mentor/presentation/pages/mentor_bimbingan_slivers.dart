import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_debounce/easy_debounce.dart';

import 'package:smartsantren/core/theme/app_colors.dart';
import 'package:smartsantren/core/theme/app_typography.dart';
import 'package:smartsantren/core/widgets/solarium_avatar.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';
import 'package:smartsantren/core/widgets/solarium_route.dart';
import 'package:smartsantren/core/widgets/solarium_empty_state.dart';
import 'package:smartsantren/core/widgets/solarium_toast.dart';
import 'package:smartsantren/core/access/access_cubit.dart';
import 'package:smartsantren/features/notifications/presentation/cubit/notification_cubit.dart';
import 'package:smartsantren/features/auth/data/models/user_model.dart';

import '../../data/models/santri_model.dart';
import '../../domain/entities/santri_search_index.dart';
import '../../domain/entities/santri_extensions.dart';
import '../../domain/repositories/santri_repository.dart';
import '../cubit/mentor_cubit.dart';
import '../cubit/mentor_state.dart';
import '../widgets/mentor_dashboard_sections.dart';
import '../widgets/mentor_progress_dialog.dart';
import 'santri_detail_page.dart';

/// Mentor Daftar Bimbingan slivers â€” extracted from mentor_dashboard_page.dart.
///
/// Contains:
/// - [buildDaftarBimbinganSlivers] â€” search + santri card list with
///   progress bar and input setoran action.

List<Widget> buildDaftarBimbinganSlivers({
  required BuildContext context,
  required MentorState state,
  required List<SantriModel> santriList,
  required bool isLoading,
  required bool isDark,
  required Color accentColor,
  required AccessState access,
}) {
  return [
    SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search
            TextField(
              decoration: InputDecoration(
                hintText: 'Cari nama atau target hafalan...',
                prefixIcon: const Icon(Icons.search, size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AppColors.borderSubtle(isDark)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AppColors.borderSubtle(isDark)),
                ),
                filled: true,
                fillColor: AppColors.surfaceControl(isDark),
                hintStyle: AppTypography.bodySmall(isDark: isDark),
              ),
              onChanged: (value) {
                EasyDebounce.debounce(
                  'mentor-search',
                  const Duration(milliseconds: 500),
                  () => context.read<MentorCubit>().searchSantris(value),
                );
              },
            ),
            if (state is MentorLoaded && state.isSearching)
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
                child: Text(
                  'Hasil Pencarian',
                  style: AppTypography.titleSmall(color: accentColor),
                ),
              ),
          ],
        ),
      ),
    ),
    if (isLoading)
      buildMentorLoadingSliver(accentColor: accentColor, isDark: isDark)
    else if (santriList.isEmpty)
      SliverPadding(
        padding: const EdgeInsets.only(top: 60),
        sliver: SliverToBoxAdapter(
          child: buildMentorEmptyState(
            icon: Icons.people_outline,
            message: 'Belum ada santri bimbingan',
          ),
        ),
      )
    else
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final santri = santriList[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SolariumCard(
                margin: EdgeInsets.zero,
                padding: EdgeInsets.zero,
                borderRadius: 20,
                enableBlur: false,
                useRepaintBoundary: true,
                onTap: () {
                  pushSolariumPage(
                    context,
                    BlocProvider.value(
                      value: context.read<MentorCubit>(),
                      child: SantriDetailPage(santri: santri),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          SolariumAvatar(
                            size: 48,
                            name: santri.name,
                            photoUrl: santri.photoUrl,
                            isDark: isDark,
                            accentColor: accentColor,
                            role: SolariumAvatarRole.santri,
                            gender: SolariumAvatarGenderParser.fromValue(
                              santri.personalia['gender'],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  santri.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.titleSmall(
                                    isDark: isDark,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Target: ${santri.activeTarget}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.labelMedium(
                                    isDark: isDark,
                                  ),
                                ),
                                if (mentorDaysSinceLastSetoranBadge(santri) !=
                                    null) ...[
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.withValues(
                                        alpha: 0.15,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      mentorDaysSinceLastSetoranBadge(santri)!,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.orange.shade800,
                                      ),
                                    ),
                                  ),
                                ],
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
                              color: AppColors.accentSurface(
                                accentColor,
                                isDark,
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Detail',
                                  style: AppTypography.labelSmall(
                                    color: accentColor,
                                  ),
                                ),
                                const SizedBox(width: 4),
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
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: santri.cumulativeProgress,
                                backgroundColor: AppColors.accentSurface(
                                  accentColor,
                                  isDark,
                                ),
                                color: accentColor,
                                minHeight: 7,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '${(santri.cumulativeProgress * 100).toInt()}%',
                            style: AppTypography.bodyBold(color: accentColor),
                          ),
                          if (access.mentorCanTransferSantri) ...[
                            const SizedBox(width: 8),
                            _MentorCardIconAction(
                              icon: Icons.swap_horiz_rounded,
                              color: accentColor,
                              tooltip: 'Ajukan transfer mentor',
                              onTap:
                                  () => _showTransferRequestSheet(
                                    context: context,
                                    santri: santri,
                                    isDark: isDark,
                                    accentColor: accentColor,
                                  ),
                            ),
                          ],
                          if (access.mentorCanInputSetoran) ...[
                            const SizedBox(width: 8),
                            _MentorCardIconAction(
                              icon: Icons.add_task_rounded,
                              color: accentColor,
                              tooltip: 'Input setoran',
                              onTap: () {
                                showDialog<Map<String, dynamic>>(
                                  context: context,
                                  builder:
                                      (_) =>
                                          MentorProgressDialog(santri: santri),
                                ).then((result) async {
                                  if (result != null && context.mounted) {
                                    final success = await context
                                        .read<MentorCubit>()
                                        .updateSantriProgress(
                                          santri.id,
                                          result,
                                        );
                                    if (!context.mounted) return;
                                    if (!success) {
                                      SolariumToast.showError(
                                        context,
                                        'Izin input setoran sedang dinonaktifkan.',
                                      );
                                      return;
                                    }
                                    HapticFeedback.mediumImpact();
                                    SolariumToast.showSuccess(
                                      context,
                                      'Penilaian untuk ${santri.name} berhasil disimpan',
                                      fromTop: true,
                                    );
                                    context
                                        .read<NotificationCubit>()
                                        .addNotification(
                                          type: 'setoran',
                                          title: 'Setoran Baru Dicatat',
                                          body:
                                              'Penilaian hafalan ${santri.name} berhasil disimpan.',
                                        );
                                  }
                                });
                              },
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }, childCount: santriList.length),
        ),
      ),
  ];
}

class _MentorCardIconAction extends StatelessWidget {
  const _MentorCardIconAction({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 22, color: color),
          ),
        ),
      ),
    );
  }
}

void _showTransferRequestSheet({
  required BuildContext context,
  required SantriModel santri,
  required bool isDark,
  required Color accentColor,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder:
        (_) => BlocProvider.value(
          value: context.read<MentorCubit>(),
          child: _MentorTransferRequestSheet(
            santri: santri,
            isDark: isDark,
            accentColor: accentColor,
          ),
        ),
  );
}

class _MentorTransferRequestSheet extends StatefulWidget {
  const _MentorTransferRequestSheet({
    required this.santri,
    required this.isDark,
    required this.accentColor,
  });

  final SantriModel santri;
  final bool isDark;
  final Color accentColor;

  @override
  State<_MentorTransferRequestSheet> createState() =>
      _MentorTransferRequestSheetState();
}

class _MentorTransferRequestSheetState
    extends State<_MentorTransferRequestSheet> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<UserModel> _targetMentors(BuildContext context) {
    final repository = context.read<SantriRepository>();
    final currentMentorId = context.read<MentorCubit>().mentorId;
    final query = SantriSearchIndex.normalize(_searchController.text);
    return repository.users.where((user) {
        if (user.role != UserRole.mentor || user.id == currentMentorId) {
          return false;
        }
        if (query.isEmpty) return true;
        return SantriSearchIndex.matchesMentor(user, query);
      }).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  @override
  Widget build(BuildContext context) {
    final mentors = _targetMentors(context);
    final isDark = widget.isDark;
    final accentColor = widget.accentColor;

    return SafeArea(
      top: false,
      child: SolariumCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        borderRadius: 28,
        glassVariant: SolariumGlassVariant.modal,
        enableBlur: true,
        blurSigma: 18,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.82,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderSubtle(isDark),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.accentSurface(accentColor, isDark),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.swap_horiz_rounded,
                      color: accentColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ajukan Transfer Mentor',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleSmall(color: accentColor),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          widget.santri.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelMedium(
                            color: AppColors.textSecondary(isDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close_rounded,
                      color: AppColors.textSecondary(isDark),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Cari mentor tujuan...',
                  prefixIcon: Icon(Icons.search_rounded, color: accentColor),
                  filled: true,
                  fillColor: AppColors.surfaceControl(isDark),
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
                    borderSide: BorderSide(color: accentColor, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.accentSurface(accentColor, isDark),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.16),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, color: accentColor),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Santri tetap berada di bimbingan Anda sampai Admin menyetujui transfer.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary(isDark),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Flexible(
                child:
                    mentors.isEmpty
                        ? const SolariumEmptyState(
                          icon: Icons.person_search_rounded,
                          title: 'Mentor tujuan tidak ditemukan',
                          subtitle:
                              'Coba kata kunci lain atau hubungi admin untuk penugasan manual.',
                        )
                        : ListView.separated(
                          shrinkWrap: true,
                          itemCount: mentors.length,
                          separatorBuilder:
                              (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final mentor = mentors[index];
                            return _MentorTransferTargetTile(
                              mentor: mentor,
                              santri: widget.santri,
                              isDark: isDark,
                              accentColor: accentColor,
                            );
                          },
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MentorTransferTargetTile extends StatelessWidget {
  const _MentorTransferTargetTile({
    required this.mentor,
    required this.santri,
    required this.isDark,
    required this.accentColor,
  });

  final UserModel mentor;
  final SantriModel santri;
  final bool isDark;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return SolariumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(12),
      borderRadius: 16,
      glassVariant: SolariumGlassVariant.control,
      shadows: const [],
      onTap: () => _submitTransfer(context),
      child: Row(
        children: [
          SolariumAvatar(
            size: 42,
            name: mentor.name,
            isDark: isDark,
            accentColor: accentColor,
            role: SolariumAvatarRole.mentor,
            gender: SolariumAvatarGenderParser.fromValue(
              mentor.personalia['gender'],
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
                  style: AppTypography.bodyBold(
                    color: AppColors.textPrimary(isDark),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  mentor.email ?? _mentorCode(mentor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelMedium(
                    color: AppColors.textSecondary(isDark),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Ajukan',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppColors.onAccent(accentColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitTransfer(BuildContext context) async {
    final success = await context.read<MentorCubit>().requestSantriTransfer(
      santri.id,
      mentor.id,
    );
    if (!context.mounted) return;
    if (!success) {
      SolariumToast.showError(
        context,
        'Pengajuan transfer belum dapat dikirim.',
      );
      return;
    }

    context.read<NotificationCubit>().addNotification(
      type: 'assignment',
      title: 'Pengajuan Transfer Mentor',
      body: '${santri.name} diajukan untuk dipindahkan ke ${mentor.name}.',
    );
    HapticFeedback.mediumImpact();
    SolariumToast.showSuccess(
      context,
      'Pengajuan transfer dikirim ke Admin',
      fromTop: true,
    );
    Navigator.of(context).pop();
  }

  String _mentorCode(UserModel mentor) {
    final explicit = mentor.personalia['mentorCode'];
    if (explicit != null && explicit.trim().isNotEmpty) return explicit;
    return 'ID ${mentor.id}';
  }
}
