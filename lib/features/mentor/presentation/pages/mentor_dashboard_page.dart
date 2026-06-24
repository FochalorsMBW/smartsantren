import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:easy_debounce/easy_debounce.dart';
import 'package:smartsantren/core/theme/app_colors.dart';
import 'package:smartsantren/core/theme/app_spacing.dart';
import 'package:smartsantren/core/theme/app_typography.dart';
import 'package:smartsantren/core/widgets/solarium_background.dart';
import 'package:smartsantren/core/widgets/solarium_avatar.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';
import 'package:smartsantren/core/widgets/solarium_floating_bottom_nav.dart';
import 'package:smartsantren/core/widgets/solarium_hero_app_bar.dart';
import 'package:smartsantren/core/widgets/solarium_sidebar.dart';
import 'package:smartsantren/core/widgets/solarium_toast.dart';
import 'package:smartsantren/core/access/access_cubit.dart';
import 'package:smartsantren/core/utils/pdf_generator.dart';
import 'package:smartsantren/core/widgets/logout_confirmation_dialog.dart';
import 'package:smartsantren/core/widgets/solarium_route.dart';

import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../profile/presentation/pages/profile_settings_page.dart';
import '../../../notifications/presentation/widgets/notification_button.dart';
import '../../../notifications/presentation/cubit/notification_cubit.dart';
import 'mentor_settings_page.dart';

import '../../data/models/santri_model.dart';
import '../../domain/entities/santri_extensions.dart';
import '../../domain/repositories/santri_repository.dart';
import '../cubit/mentor_cubit.dart';
import '../cubit/mentor_state.dart';
import './santri_detail_page.dart';
import '../widgets/mentor_add_santri_dialog.dart';
import '../widgets/mentor_dashboard_sections.dart';
import '../widgets/mentor_new_santri_dialog.dart';
import '../widgets/mentor_progress_dialog.dart';

import 'mentor_bimbingan_slivers.dart';
import 'mentor_penerimaan_slivers.dart';

// ─── Helpers ──────────────────────────────────────────────────────────────

String _getMentorGreetingName(BuildContext context) {
  final authState = context.read<AuthCubit>().state;
  if (authState is Authenticated && authState.user.name.isNotEmpty) {
    return authState.user.name;
  }
  return 'Ustadz';
}

// ─── Page Entry ──────────────────────────────────────────────────────────

/// Dashboard Utama Role Mentor — thin orchestrator.
///
/// Delegates section content to extracted sliver builders:
/// - Overview → [buildMentorOverviewSlivers] (mentor_dashboard_sections.dart)
/// - Bimbingan → [buildDaftarBimbinganSlivers] (mentor_bimbingan_slivers.dart)
/// - Penerimaan → [buildPenerimaanSetoranSlivers] (mentor_penerimaan_slivers.dart)
/// - Laporan → [buildMentorLaporanSlivers] (mentor_dashboard_sections.dart)
/// - Settings → [MentorSettingsPanel] (mentor_settings_page.dart)
class MentorDashboardPage extends StatefulWidget {
  const MentorDashboardPage({super.key});

  @override
  State<MentorDashboardPage> createState() => _MentorDashboardPageState();
}

class _MentorDashboardPageState extends State<MentorDashboardPage> {
  late MentorCubit _mentorCubit;
  String _activeMenu = 'Overview';
  String _laporanSegment = 'tindak_lanjut';
  String _penerimaanFilterPeriod = 'semua';
  String? _penerimaanFilterSantriId;
  String _penerimaanFilterType = 'semua';
  bool _isExportingMentorReport = false;

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthCubit>().state;
    String mentorId = '2';
    if (authState is Authenticated) {
      mentorId = authState.user.id;
    }
    _mentorCubit = MentorCubit(
      context.read<SantriRepository>(),
      mentorId,
      accessCubit: context.read<AccessCubit>(),
    )..fetchSantriList();
  }

  @override
  void dispose() {
    EasyDebounce.cancel('mentor-search');
    _mentorCubit.close();
    super.dispose();
  }

  void _navigate(String menu) {
    setState(() => _activeMenu = menu);
    final scaffold = Scaffold.maybeOf(context);
    if (scaffold?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _exportMentorReport(List<SantriModel> santriList) async {
    if (_isExportingMentorReport) return;
    if (santriList.isEmpty) {
      SolariumToast.showInfo(
        context,
        'Belum ada santri bimbingan untuk diekspor.',
        fromTop: true,
      );
      return;
    }

    setState(() => _isExportingMentorReport = true);
    try {
      await PdfGenerator.generateMentorReport(santriList, context);
    } finally {
      if (mounted) {
        setState(() => _isExportingMentorReport = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _mentorCubit,
      child: _MentorDashboardView(
        activeMenu: _activeMenu,
        laporanSegment: _laporanSegment,
        isExportingMentorReport: _isExportingMentorReport,
        onMenuSelected: _navigate,
        onLaporanSegmentChanged: (s) => setState(() => _laporanSegment = s),
        onExportMentorReport: _exportMentorReport,
        penerimaanFilterPeriod: _penerimaanFilterPeriod,
        penerimaanFilterSantriId: _penerimaanFilterSantriId,
        penerimaanFilterType: _penerimaanFilterType,
        onPenerimaanFilterChanged: (period, santriId, type) {
          setState(() {
            _penerimaanFilterPeriod = period;
            _penerimaanFilterSantriId = santriId;
            _penerimaanFilterType = type;
          });
        },
      ),
    );
  }
}

// ─── Dashboard View ─────────────────────────────────────────────────────

class _MentorDashboardView extends StatelessWidget {
  final String activeMenu;
  final String laporanSegment;
  final bool isExportingMentorReport;
  final Function(String) onMenuSelected;
  final ValueChanged<String> onLaporanSegmentChanged;
  final Future<void> Function(List<SantriModel> santriList)
  onExportMentorReport;
  final String penerimaanFilterPeriod;
  final String? penerimaanFilterSantriId;
  final String penerimaanFilterType;
  final void Function(String period, String? santriId, String type)
  onPenerimaanFilterChanged;

  const _MentorDashboardView({
    required this.activeMenu,
    required this.laporanSegment,
    required this.isExportingMentorReport,
    required this.onMenuSelected,
    required this.onLaporanSegmentChanged,
    required this.onExportMentorReport,
    this.penerimaanFilterPeriod = 'semua',
    this.penerimaanFilterSantriId,
    this.penerimaanFilterType = 'semua',
    required this.onPenerimaanFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = theme.colorScheme.primary;
    final isDesktop = AppSpacing.isDesktop(context);

    return BlocBuilder<AccessCubit, AccessState>(
      builder: (context, access) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          extendBodyBehindAppBar: true,
          extendBody: false,
          drawer:
              isDesktop
                  ? null
                  : Drawer(
                    width: 280,
                    backgroundColor: AppColors.scaffoldBackground(isDark),
                    child: _buildSidebar(context, isDark, accentColor, (menu) {
                      onMenuSelected(menu);
                      Navigator.pop(context);
                    }),
                  ),
          bottomNavigationBar:
              isDesktop
                  ? null
                  : SolariumFloatingBottomNav(
                    child: SolariumCurvedBottomNav(
                      items: const [
                        SolariumCurvedBottomNavItem(
                          icon: Icons.grid_view_rounded,
                          label: 'Beranda',
                        ),
                        SolariumCurvedBottomNavItem(
                          icon: Icons.people_rounded,
                          label: 'Bimbingan',
                        ),
                        SolariumCurvedBottomNavItem(
                          icon: Icons.how_to_reg_rounded,
                          label: 'Setoran',
                        ),
                        SolariumCurvedBottomNavItem(
                          icon: Icons.analytics_rounded,
                          label: 'Laporan',
                        ),
                      ],
                      selectedIndex: _mentorNavIndex(activeMenu),
                      onTap: (i) {
                        const menus = [
                          'Overview',
                          'Daftar Bimbingan',
                          'Penerimaan Setoran',
                          'Laporan',
                        ];
                        onMenuSelected(menus[i]);
                      },
                      isDark: isDark,
                      accentColor: accentColor,
                    ),
                  ),
          body: SolariumBackground(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Desktop Sidebar
                AnimatedContainer(
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeInOutQuart,
                  width: isDesktop ? AppSpacing.sidebarWidth : 0,
                  decoration: const BoxDecoration(color: Colors.transparent),
                  clipBehavior: Clip.antiAlias,
                  child: OverflowBox(
                    minWidth: 0,
                    maxWidth: AppSpacing.sidebarWidth,
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: AppSpacing.sidebarWidth,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        transitionBuilder:
                            (child, anim) => FadeTransition(
                              opacity: anim,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(-0.2, 0),
                                  end: Offset.zero,
                                ).animate(
                                  CurvedAnimation(
                                    parent: anim,
                                    curve: Curves.easeOutQuart,
                                  ),
                                ),
                                child: child,
                              ),
                            ),
                        child:
                            isDesktop
                                ? KeyedSubtree(
                                  key: const ValueKey('mentor_sidebar_active'),
                                  child: _buildSidebar(
                                    context,
                                    isDark,
                                    accentColor,
                                    onMenuSelected,
                                  ),
                                )
                                : const SizedBox.shrink(
                                  key: ValueKey('mentor_sidebar_none'),
                                ),
                      ),
                    ),
                  ),
                ),

                // Main Content
                Expanded(
                  child: BlocBuilder<MentorCubit, MentorState>(
                    builder: (context, state) {
                      bool isLoading =
                          state is MentorLoading || state is MentorInitial;
                      List<SantriModel> santriList = [];

                      if (state is MentorLoaded) {
                        santriList = state.santriList;
                      }

                      return RefreshIndicator(
                        onRefresh:
                            () async =>
                                context.read<MentorCubit>().fetchSantriList(),
                        color: accentColor,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 500),
                          switchInCurve: Curves.easeOutQuart,
                          switchOutCurve: Curves.easeInQuart,
                          transitionBuilder: (child, animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0.02, 0),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              ),
                            );
                          },
                          child: CustomScrollView(
                            key: ValueKey(activeMenu),
                            slivers: [
                              // Hero App Bar
                              SolariumHeroAppBar(
                                name:
                                    'Marhaban, ${_getMentorGreetingName(context)}!',
                                greeting:
                                    'Assalamu\'alaikum Warahmatullahi Wabarakatuh',
                                isDark: isDark,
                                isDesktop: isDesktop,
                                accentColor: accentColor,
                                badges: [
                                  SolariumHeroBadge(
                                    value: '${santriList.length}',
                                    label: 'Santri',
                                    accentColor: accentColor,
                                    isDark: isDark,
                                  ),
                                ],
                                actions: [
                                  NotificationButton(
                                    foregroundColor: AppColors.textPrimary(
                                      isDark,
                                    ),
                                  ),
                                  _buildProfileMenu(
                                    context,
                                    isDark,
                                    accentColor,
                                  ),
                                ],
                              ),

                              // Active Content
                              ..._buildActiveSlivers(
                                context,
                                state,
                                santriList,
                                isLoading,
                                isDark,
                                accentColor,
                                access,
                              ),

                              // Bottom clearance
                              SliverPadding(
                                padding: EdgeInsets.only(
                                  bottom:
                                      isDesktop
                                          ? 32
                                          : SolariumFloatingBottomNav.contentBottomClearance(
                                            context,
                                          ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── Active Slivers Router ──────────────────────────────────────────────

  List<Widget> _buildActiveSlivers(
    BuildContext context,
    MentorState state,
    List<SantriModel> santriList,
    bool isLoading,
    bool isDark,
    Color accentColor,
    AccessState access,
  ) {
    switch (activeMenu) {
      case 'Overview':
        return buildMentorOverviewSlivers(
          santriList: santriList,
          isLoading: isLoading,
          isDark: isDark,
          accentColor: accentColor,
          access: access,
          onShowRegistrationRequestDialog: () {
            showDialog(
              context: context,
              builder:
                  (_) => BlocProvider.value(
                    value: context.read<MentorCubit>(),
                    child: const MentorNewSantriDialog(),
                  ),
            );
          },
          onShowAddSantriDialog: () {
            showDialog(
              context: context,
              builder:
                  (_) => BlocProvider.value(
                    value: context.read<MentorCubit>(),
                    child: const MentorAddSantriDialog(),
                  ),
            );
          },
          onOpenDaftarBimbingan: () => onMenuSelected('Daftar Bimbingan'),
          onShowQuickInputSetoranSheet:
              (prioritasSantri) => _showQuickInputSetoranSheet(
                context,
                prioritasSantri,
                accentColor,
                isDark,
              ),
          onOpenSantriDetail:
              (santri) => pushSolariumPage(
                context,
                BlocProvider.value(
                  value: context.read<MentorCubit>(),
                  child: SantriDetailPage(santri: santri),
                ),
              ),
        );
      case 'Daftar Bimbingan':
        return buildDaftarBimbinganSlivers(
          context: context,
          state: state,
          santriList: santriList,
          isLoading: isLoading,
          isDark: isDark,
          accentColor: accentColor,
          access: access,
        );
      case 'Penerimaan Setoran':
        return buildPenerimaanSetoranSlivers(
          context: context,
          state: state,
          santriList: santriList,
          isLoading: isLoading,
          isDark: isDark,
          accentColor: accentColor,
          access: access,
          filterPeriod: penerimaanFilterPeriod,
          filterSantriId: penerimaanFilterSantriId,
          filterType: penerimaanFilterType,
          onFilterChanged: onPenerimaanFilterChanged,
        );
      case 'Laporan':
        return buildMentorLaporanSlivers(
          context: context,
          santriList: santriList,
          isLoading: isLoading,
          isDark: isDark,
          accentColor: accentColor,
          laporanSegment: laporanSegment,
          onLaporanSegmentChanged: onLaporanSegmentChanged,
          isExporting: isExportingMentorReport,
          onExportPdf: () => onExportMentorReport(santriList),
          onOpenSantriDetail:
              (santri) => pushSolariumPage(
                context,
                BlocProvider.value(
                  value: context.read<MentorCubit>(),
                  child: SantriDetailPage(santri: santri),
                ),
              ),
        );
      case 'Settings':
        return [
          SliverFillRemaining(
            hasScrollBody: true,
            child: MentorSettingsPanel(),
          ),
        ];
      default:
        return buildDaftarBimbinganSlivers(
          context: context,
          state: state,
          santriList: santriList,
          isLoading: isLoading,
          isDark: isDark,
          accentColor: accentColor,
          access: access,
        );
    }
  }

  // ─── Sidebar ──────────────────────────────────────────────────────────

  Widget _buildSidebar(
    BuildContext context,
    bool isDark,
    Color accentColor,
    Function(String) onTap,
  ) {
    return SolariumSidebar(
      isDark: isDark,
      accentColor: accentColor,
      sections: [
        SolariumSidebarSection(
          items: [
            SolariumSidebarItem(
              icon: Icons.grid_view_rounded,
              title: 'Overview',
              isActive: activeMenu == 'Overview',
              onTap: () => onTap('Overview'),
            ),
          ],
        ),
        SolariumSidebarSection(
          title: 'Bimbingan',
          isGrouped: true,
          items: [
            SolariumSidebarItem(
              icon: Icons.people_rounded,
              title: 'Daftar Bimbingan',
              isActive: activeMenu == 'Daftar Bimbingan',
              onTap: () => onTap('Daftar Bimbingan'),
            ),
            SolariumSidebarItem(
              icon: Icons.fact_check_rounded,
              title: 'Penerimaan Setoran',
              isActive: activeMenu == 'Penerimaan Setoran',
              onTap: () => onTap('Penerimaan Setoran'),
            ),
            SolariumSidebarItem(
              icon: Icons.analytics_rounded,
              title: 'Laporan',
              isActive: activeMenu == 'Laporan',
              onTap: () => onTap('Laporan'),
            ),
          ],
        ),
        SolariumSidebarSection(
          items: [
            SolariumSidebarItem(
              icon: Icons.logout_rounded,
              title: 'Log Out',
              activeColor: Colors.redAccent,
              onTap: () {
                showDialog(
                  context: context,
                  builder:
                      (dCtx) => LogoutConfirmationDialog(
                        onConfirm: () => context.read<AuthCubit>().logout(),
                      ),
                );
              },
            ),
          ],
        ),
      ],
      footer: SolariumSidebarUserBadge(
        name: _getMentorGreetingName(context),
        role: 'Mentor',
        isDark: isDark,
        accentColor: accentColor,
      ),
    );
  }

  // ─── Nav Helpers ──────────────────────────────────────────────────────

  int _mentorNavIndex(String menu) {
    switch (menu) {
      case 'Overview':
        return 0;
      case 'Daftar Bimbingan':
        return 1;
      case 'Penerimaan Setoran':
        return 2;
      case 'Laporan':
        return 3;
      case 'Settings':
        return 4;
      default:
        return 1;
    }
  }

  // ─── Quick Input Sheet ──────────────────────────────────────────────────

  void _showQuickInputSetoranSheet(
    BuildContext context,
    List<SantriModel> santriList,
    Color accentColor,
    bool isDark,
  ) {
    if (santriList.isEmpty) {
      AppPopup.info(context, 'Belum ada santri binaan untuk diinput setoran.');
      return;
    }
    AppPopup.sheet(
      context,
      builder: (ctx) {
        final selectableSantri = santriList.take(5).toList(growable: false);
        return Align(
          alignment: Alignment.bottomCenter,
          child: SolariumCard(
            margin: EdgeInsets.zero,
            padding: EdgeInsets.zero,
            borderRadius: 28,
            enableBlur: true,
            blurSigma: 18,
            glassVariant: SolariumGlassVariant.modal,
            child: SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(ctx).height * 0.72,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                      const SizedBox(height: 20),
                      Text(
                        'Pilih Santri untuk Input Setoran',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleMedium(
                          color: accentColor,
                        ).copyWith(letterSpacing: 0),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Pilih santri yang akan menerima catatan setoran baru.',
                        style: AppTypography.bodySmall(
                          color: AppColors.textSecondary(isDark),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: selectableSantri.length,
                          separatorBuilder:
                              (_, __) => const SizedBox(height: 10),
                          itemBuilder: (ctx, index) {
                            final santri = selectableSantri[index];
                            return Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () {
                                  Navigator.pop(ctx);
                                  Future.delayed(
                                    const Duration(milliseconds: 150),
                                    () {
                                      if (!context.mounted) return;
                                      showDialog<Map<String, dynamic>>(
                                        context: context,
                                        builder:
                                            (_) => MentorProgressDialog(
                                              santri: santri,
                                            ),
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
                                  );
                                },
                                borderRadius: BorderRadius.circular(18),
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minHeight: 72,
                                  ),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceControl(isDark),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: AppColors.borderSubtle(isDark),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      SolariumAvatar(
                                        size: 44,
                                        name: santri.name,
                                        photoUrl: santri.photoUrl,
                                        isDark: isDark,
                                        accentColor: accentColor,
                                        role: SolariumAvatarRole.santri,
                                        gender:
                                            SolariumAvatarGenderParser.fromValue(
                                              santri.personalia['gender'],
                                            ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              santri.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography.bodyBold(
                                                color: AppColors.textPrimary(
                                                  isDark,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'Target: ${santri.activeTarget}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography.labelMedium(
                                                color: AppColors.textSecondary(
                                                  isDark,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: accentColor.withValues(
                                            alpha: isDark ? 0.18 : 0.10,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.add_task_rounded,
                                          color: accentColor,
                                          size: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ─── Profile Menu ─────────────────────────────────────────────────────

  Widget _buildProfileMenu(
    BuildContext context,
    bool isDark,
    Color accentColor,
  ) {
    return PopupMenuButton<String>(
      tooltip: '',
      offset: const Offset(0, 50),
      onSelected: (value) {
        if (value == 'logout') {
          showDialog(
            context: context,
            builder:
                (dCtx) => LogoutConfirmationDialog(
                  onConfirm: () => context.read<AuthCubit>().logout(),
                ),
          );
        }
        if (value == 'profile') {
          pushSolariumPage(context, const ProfileSettingsPage());
        }
        if (value == 'app_settings') {
          pushSolariumPage(context, const MentorSettingsPage());
        }
      },
      itemBuilder:
          (ctx) => [
            PopupMenuItem(
              value: 'profile',
              child: Row(
                children: [
                  Icon(Icons.person_outline, size: 20, color: accentColor),
                  const SizedBox(width: 12),
                  Text(
                    'Profil Saya',
                    style: AppTypography.bodyMedium(isDark: isDark),
                  ),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'app_settings',
              child: Row(
                children: [
                  Icon(Icons.tune_rounded, size: 20, color: accentColor),
                  const SizedBox(width: 12),
                  Text(
                    'Preferensi Aplikasi',
                    style: AppTypography.bodyMedium(isDark: isDark),
                  ),
                ],
              ),
            ),
            const PopupMenuDivider(),
            PopupMenuItem(
              value: 'logout',
              child: Row(
                children: [
                  const Icon(
                    Icons.logout_rounded,
                    size: 20,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Log Out',
                    style: AppTypography.bodyBold(color: Colors.redAccent),
                  ),
                ],
              ),
            ),
          ],
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.borderSubtle(isDark), width: 2),
        ),
        child: CircleAvatar(
          radius: 16,
          backgroundColor: accentColor.withValues(alpha: 0.1),
          child: Text(
            _getMentorGreetingName(context)[0],
            style: AppTypography.labelSmall(
              color: isDark ? Colors.white : accentColor,
            ),
          ),
        ),
      ),
    );
  }
}
