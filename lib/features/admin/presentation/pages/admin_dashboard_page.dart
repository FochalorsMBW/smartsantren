import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:smartsantren/core/theme/app_colors.dart';
import 'package:smartsantren/core/theme/app_spacing.dart';
import 'package:smartsantren/core/theme/app_typography.dart';
import 'package:smartsantren/core/utils/pdf_generator.dart';
import 'package:smartsantren/core/access/access_cubit.dart';
import 'package:smartsantren/core/widgets/solarium_background.dart';
import 'package:smartsantren/core/widgets/solarium_floating_bottom_nav.dart';
import 'package:smartsantren/core/widgets/solarium_hero_app_bar.dart';
import 'package:smartsantren/core/widgets/solarium_sidebar.dart';
import 'package:smartsantren/core/widgets/solarium_state_widgets.dart';
import 'package:smartsantren/core/widgets/solarium_skeleton.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';
import 'package:smartsantren/core/widgets/solarium_toast.dart';

import 'package:smartsantren/features/auth/data/models/user_model.dart';
import 'package:smartsantren/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:smartsantren/features/notifications/presentation/widgets/notification_button.dart';
import 'package:smartsantren/features/profile/presentation/pages/app_preferences_page.dart';
import 'package:smartsantren/features/profile/presentation/pages/profile_settings_page.dart';
import 'package:smartsantren/core/widgets/logout_confirmation_dialog.dart';
import 'package:smartsantren/core/widgets/solarium_route.dart';

import '../cubit/admin_cubit.dart';
import '../widgets/add_user_form.dart';
import '../widgets/admin_dashboard_sections.dart';
import 'admin_mentor_slivers.dart';
import 'admin_sistem_slivers.dart';

import 'package:smartsantren/features/admin/presentation/registered_santri_directory_slivers.dart';

// ─── Navigation Enums ────────────────────────────────────────────────────────

enum AdminTopNav { overview, santri, mentor, sistem }

enum AdminSantriSeg { direktori, rekapitulasi }

enum AdminMentorSeg { direktori, binaan, monitoring }

enum AdminSistemSeg { pengaturan, hierarki }

// ─── Page Entry ──────────────────────────────────────────────────────────────

/// Admin Dashboard — The main orchestrator page.
///
/// Delegates all section content to extracted sliver builders:
/// - Overview → [buildAdminOverviewSlivers] (admin_dashboard_sections.dart)
/// - Santri → [buildRegisteredSantriDirectorySlivers] / [buildAdminRekapitulasiSlivers]
/// - Mentor → [buildAdminDirektoriMentorSlivers] etc. (admin_mentor_slivers.dart)
/// - Sistem → [buildAdminSettingsSlivers] / [buildAdminHierarkiSlivers] (admin_sistem_slivers.dart)
class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  AdminTopNav _topNav = AdminTopNav.overview;
  AdminSantriSeg _santriSeg = AdminSantriSeg.direktori;
  AdminMentorSeg _mentorSeg = AdminMentorSeg.direktori;
  AdminSistemSeg _sistemSeg = AdminSistemSeg.pengaturan;
  bool _bannerDismissed = false;
  bool _isLoadingPondokProfile = true;

  static const _pondokNameKey = 'pondok_profile_name';
  static const _pondokAddressKey = 'pondok_profile_address';
  static const _pondokContactKey = 'pondok_profile_contact';

  final ValueNotifier<String> pondokName = ValueNotifier<String>(
    'Pondok Pesantren SmartSantren',
  );
  final ValueNotifier<String> pondokAddress = ValueNotifier<String>(
    'Belum diisi',
  );
  final ValueNotifier<String> pondokContact = ValueNotifier<String>(
    'Belum diisi',
  );

  late final TextEditingController _santriSearchController;
  late final TextEditingController _mentorSearchController;

  @override
  void initState() {
    super.initState();
    _santriSearchController = TextEditingController();
    _mentorSearchController = TextEditingController();
    unawaited(_loadPondokProfile());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AdminCubit>().refreshFromRepository();
      }
    });
  }

  @override
  void dispose() {
    _santriSearchController.dispose();
    _mentorSearchController.dispose();
    pondokName.removeListener(_persistPondokProfile);
    pondokAddress.removeListener(_persistPondokProfile);
    pondokContact.removeListener(_persistPondokProfile);
    pondokName.dispose();
    pondokAddress.dispose();
    pondokContact.dispose();
    super.dispose();
  }

  Future<void> _loadPondokProfile() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    pondokName.value = prefs.getString(_pondokNameKey) ?? pondokName.value;
    pondokAddress.value =
        prefs.getString(_pondokAddressKey) ?? pondokAddress.value;
    pondokContact.value =
        prefs.getString(_pondokContactKey) ?? pondokContact.value;

    _isLoadingPondokProfile = false;
    pondokName.addListener(_persistPondokProfile);
    pondokAddress.addListener(_persistPondokProfile);
    pondokContact.addListener(_persistPondokProfile);
  }

  void _persistPondokProfile() {
    if (_isLoadingPondokProfile) return;
    unawaited(_savePondokProfile());
  }

  Future<void> _savePondokProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pondokNameKey, pondokName.value);
    await prefs.setString(_pondokAddressKey, pondokAddress.value);
    await prefs.setString(_pondokContactKey, pondokContact.value);
  }

  void _resetDirectoryControlsOnSectionChange(AdminTopNav previousTopNav) {
    if (_topNav == previousTopNav) return;
    EasyDebounce.cancel('admin-search-registered');
    EasyDebounce.cancel('admin-mentor-search');
    _santriSearchController.clear();
    _mentorSearchController.clear();
    context.read<AdminCubit>().resetDirectoryControls(
      santriLimit: _santriDirectoryLimit(context),
      mentorLimit: _mentorDirectoryLimit(context),
    );
  }

  void _navigate(String menu) {
    final previousTopNav = _topNav;
    setState(() {
      switch (menu) {
        case 'Overview':
          _topNav = AdminTopNav.overview;
          break;
        case 'Direktori Santri':
        case 'Daftar & Registrasi':
          _topNav = AdminTopNav.santri;
          _santriSeg = AdminSantriSeg.direktori;
          break;
        case 'Rekapitulasi Ibadah':
          _topNav = AdminTopNav.santri;
          _santriSeg = AdminSantriSeg.rekapitulasi;
          break;
        case 'Direktori Mentor':
          _topNav = AdminTopNav.mentor;
          _mentorSeg = AdminMentorSeg.direktori;
          break;
        case 'Santri Binaan':
          _topNav = AdminTopNav.mentor;
          _mentorSeg = AdminMentorSeg.binaan;
          break;
        case 'Monitoring':
        case 'Performa':
          _topNav = AdminTopNav.mentor;
          _mentorSeg = AdminMentorSeg.monitoring;
          break;
        case 'Pengaturan':
          _topNav = AdminTopNav.sistem;
          _sistemSeg = AdminSistemSeg.pengaturan;
          break;
        case 'Hierarki & Akses':
          _topNav = AdminTopNav.sistem;
          _sistemSeg = AdminSistemSeg.hierarki;
          break;
      }
    });
    _resetDirectoryControlsOnSectionChange(previousTopNav);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = theme.colorScheme.primary;
    final isDesktop = AppSpacing.isDesktop(context);

    return Scaffold(
      drawer:
          isDesktop
              ? null
              : Drawer(
                width: 280,
                backgroundColor: AppColors.scaffoldBackground(isDark),
                child: _buildSidebar(isDark, accentColor, (menu) {
                  _navigate(menu);
                  Navigator.pop(context);
                }),
              ),
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      extendBody: false,
      bottomNavigationBar:
          isDesktop ? null : _buildBottomNav(isDark, accentColor),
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
                              key: const ValueKey('sidebar_active'),
                              child: _buildSidebar(
                                isDark,
                                accentColor,
                                _navigate,
                              ),
                            )
                            : const SizedBox.shrink(
                              key: ValueKey('sidebar_none'),
                            ),
                  ),
                ),
              ),
            ),

            // Main Content
            Expanded(
              child: BlocBuilder<AdminCubit, AdminState>(
                builder: (context, state) {
                  if (state is AdminLoading || state is AdminInitial) {
                    return SolariumSkeleton(
                      enabled: true,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Skeleton stat cards row
                            Row(
                              children: List.generate(
                                3,
                                (_) => Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: SolariumCard(
                                      enableBlur: false,
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            height: 12,
                                            width: 60,
                                            color: Colors.grey,
                                          ),
                                          const SizedBox(height: 8),
                                          Container(
                                            height: 20,
                                            width: 40,
                                            color: Colors.grey,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Skeleton list items
                            ...List.generate(
                              5,
                              (_) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: SolariumCard(
                                  enableBlur: false,
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              height: 14,
                                              width: 120,
                                              color: Colors.grey,
                                            ),
                                            const SizedBox(height: 6),
                                            Container(
                                              height: 10,
                                              width: 80,
                                              color: Colors.grey,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (state is AdminLoaded) {
                    return _buildMainContent(
                      context,
                      state,
                      isDark,
                      accentColor,
                      isDesktop,
                    );
                  }

                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: SolariumErrorState(
                        title: 'Dashboard admin belum bisa dimuat',
                        subtitle:
                            state is AdminError
                                ? state.message
                                : 'Terjadi kesalahan yang belum dikenali.',
                        actionLabel: 'Coba lagi',
                        onAction:
                            () => context.read<AdminCubit>().fetchAdminData(),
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
  }

  // ─── Main Scrollable Content ──────────────────────────────────────────────

  Widget _buildMainContent(
    BuildContext context,
    AdminLoaded state,
    bool isDark,
    Color accentColor,
    bool isDesktop,
  ) {
    _ensureActiveDirectoryLoaded(context, state);
    final maintenanceMode = context.watch<AccessCubit>().state.maintenanceMode;

    return AnimatedSwitcher(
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
      child: NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification scrollInfo) {
          if (scrollInfo.metrics.extentAfter < 480) {
            _loadMoreActiveDirectory(context);
          }
          return false;
        },
        child: CustomScrollView(
          key: ValueKey('$_topNav|$_santriSeg|$_mentorSeg|$_sistemSeg'),
          slivers: [
            // Hero App Bar
            SolariumHeroAppBar(
              name: 'Admin Pusat',
              isDark: isDark,
              isDesktop: isDesktop,
              accentColor: accentColor,
              badges: [
                SolariumHeroBadge(
                  value: '${state.totalSantriCount}',
                  label: 'Santri',
                  accentColor: accentColor,
                  isDark: isDark,
                ),
                SolariumHeroBadge(
                  value: '${state.totalMentorCount}',
                  label: 'Mentor',
                  accentColor: accentColor,
                  isDark: isDark,
                ),
                SolariumHeroBadge(
                  value: 'Sistem',
                  label: maintenanceMode ? 'Perawatan' : 'Aktif',
                  accentColor: accentColor,
                  isDark: isDark,
                ),
              ],
              actions: [
                NotificationButton(
                  foregroundColor: isDark ? Colors.white70 : Colors.black54,
                ),
                _buildProfileMenu(isDark, accentColor),
                const SizedBox(width: 8),
              ],
            ),

            // Dismissible Notification Banner
            if (!_bannerDismissed && _unassignedSantriCount(state) > 0)
              _buildBannerSliver(state, isDark, accentColor, isDesktop),

            // Segment Tabs
            ..._buildSegmentSlivers(accentColor, isDark),

            // Active Content Slivers
            ..._buildActiveSlivers(
              context,
              state,
              isDark,
              accentColor,
              isDesktop,
            ),

            // Bottom Clearance
            SliverPadding(
              padding: EdgeInsets.only(
                bottom:
                    isDesktop
                        ? 32
                        : SolariumFloatingBottomNav.contentBottomClearance(
                          context,
                          navHeight: _shouldShowBottomAddAction() ? 105 : 75,
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _santriDirectoryLimit(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 900) return 80;
    if (width >= 600) return 60;
    return 40;
  }

  int _mentorDirectoryLimit(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 900) return 40;
    if (width >= 600) return 30;
    return 20;
  }

  void _ensureActiveDirectoryLoaded(BuildContext context, AdminLoaded state) {
    if (_topNav == AdminTopNav.santri &&
        _santriSeg == AdminSantriSeg.direktori &&
        state.santriDirectory.shouldLoadInitial(
          _santriDirectoryLimit(context),
        )) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        context.read<AdminCubit>().refreshSantriDirectory(
          limit: _santriDirectoryLimit(context),
        );
      });
    }

    if (_topNav == AdminTopNav.mentor &&
        (_mentorSeg == AdminMentorSeg.direktori ||
            _mentorSeg == AdminMentorSeg.monitoring) &&
        state.mentorDirectory.shouldLoadInitial(
          _mentorDirectoryLimit(context),
        )) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        context.read<AdminCubit>().refreshMentorDirectory(
          limit: _mentorDirectoryLimit(context),
        );
      });
    }
  }

  void _loadMoreActiveDirectory(BuildContext context) {
    if (_topNav == AdminTopNav.santri &&
        _santriSeg == AdminSantriSeg.direktori) {
      context.read<AdminCubit>().loadMoreSantriDirectory();
      return;
    }

    if (_topNav == AdminTopNav.mentor &&
        (_mentorSeg == AdminMentorSeg.direktori ||
            _mentorSeg == AdminMentorSeg.monitoring)) {
      context.read<AdminCubit>().loadMoreMentorDirectory();
    }
  }

  // ─── Sidebar ──────────────────────────────────────────────────────────────

  Widget _buildSidebar(bool isDark, Color accentColor, Function(String) onTap) {
    return SolariumSidebar(
      isDark: isDark,
      accentColor: accentColor,
      sections: [
        SolariumSidebarSection(
          items: [
            SolariumSidebarItem(
              icon: Icons.grid_view_rounded,
              title: 'Overview',
              isActive: _topNav == AdminTopNav.overview,
              onTap: () => onTap('Overview'),
            ),
          ],
        ),
        SolariumSidebarSection(
          title: 'Direktori',
          isGrouped: true,
          items: [
            SolariumSidebarItem(
              icon: Icons.people_alt_rounded,
              title: 'Santri',
              isActive:
                  _topNav == AdminTopNav.santri &&
                  _santriSeg == AdminSantriSeg.direktori,
              onTap: () => onTap('Direktori Santri'),
            ),
            SolariumSidebarItem(
              icon: Icons.analytics_rounded,
              title: 'Rekap Ibadah',
              isActive:
                  _topNav == AdminTopNav.santri &&
                  _santriSeg == AdminSantriSeg.rekapitulasi,
              onTap: () => onTap('Rekapitulasi Ibadah'),
            ),
            SolariumSidebarItem(
              icon: Icons.supervisor_account_rounded,
              title: 'Mentor',
              isActive:
                  _topNav == AdminTopNav.mentor &&
                  _mentorSeg == AdminMentorSeg.direktori,
              onTap: () => onTap('Direktori Mentor'),
            ),
            SolariumSidebarItem(
              icon: Icons.people_outline_rounded,
              title: 'Binaan',
              isActive:
                  _topNav == AdminTopNav.mentor &&
                  _mentorSeg == AdminMentorSeg.binaan,
              onTap: () => onTap('Santri Binaan'),
            ),
            SolariumSidebarItem(
              icon: Icons.monitor_heart_rounded,
              title: 'Monitoring',
              isActive:
                  _topNav == AdminTopNav.mentor &&
                  _mentorSeg == AdminMentorSeg.monitoring,
              onTap: () => onTap('Monitoring'),
            ),
          ],
        ),
        SolariumSidebarSection(
          title: 'Pengaturan',
          isGrouped: true,
          items: [
            SolariumSidebarItem(
              icon: Icons.tune_rounded,
              title: 'Pengaturan',
              isActive:
                  _topNav == AdminTopNav.sistem &&
                  _sistemSeg == AdminSistemSeg.pengaturan,
              onTap: () => onTap('Pengaturan'),
            ),
            SolariumSidebarItem(
              icon: Icons.account_tree_rounded,
              title: 'Hierarki & Akses',
              isActive:
                  _topNav == AdminTopNav.sistem &&
                  _sistemSeg == AdminSistemSeg.hierarki,
              onTap: () => onTap('Hierarki & Akses'),
            ),
          ],
        ),
        SolariumSidebarSection(
          items: [
            SolariumSidebarItem(
              icon: Icons.logout_rounded,
              title: 'Keluar',
              activeColor: Colors.redAccent,
              onTap: () {
                showDialog(
                  context: context,
                  builder:
                      (ctx) => LogoutConfirmationDialog(
                        onConfirm: () => context.read<AuthCubit>().logout(),
                      ),
                );
              },
            ),
          ],
        ),
      ],
      footer: SolariumSidebarUserBadge(
        name: 'Admin Pusat',
        role: 'Super Admin',
        isDark: isDark,
        accentColor: accentColor,
      ),
    );
  }

  // ─── Bottom Navigation (Mobile) ───────────────────────────────────────────

  Widget _buildBottomNav(bool isDark, Color accentColor) {
    const navHeight = 75.0;
    const navWithActionHeight = 105.0;
    final items = <SolariumCurvedBottomNavItem>[
      const SolariumCurvedBottomNavItem(
        icon: Icons.grid_view_rounded,
        label: 'Dashboard',
      ),
      const SolariumCurvedBottomNavItem(
        icon: Icons.people_rounded,
        label: 'Santri',
      ),
      const SolariumCurvedBottomNavItem(
        icon: Icons.supervisor_account_rounded,
        label: 'Mentor',
      ),
      const SolariumCurvedBottomNavItem(
        icon: Icons.tune_rounded,
        label: 'Sistem',
      ),
    ];

    final showAddAction = _shouldShowBottomAddAction();

    final containerHeight = showAddAction ? navWithActionHeight : navHeight;

    return SolariumFloatingBottomNav(
      child: SizedBox(
        height: containerHeight,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: navHeight,
              child: SolariumCurvedBottomNav(
                navigationKey: const ValueKey('admin_curved_nav'),
                items: items,
                selectedIndex: _actualNavIndex(),
                onTap: _handleNavTap,
                isDark: isDark,
                accentColor: accentColor,
              ),
            ),
            Positioned(
              bottom: 54,
              left: 0,
              right: 0,
              child: Center(
                child: _AdminBottomAddAction(
                  isVisible: showAddAction,
                  isDark: isDark,
                  accentColor: accentColor,
                  onPressed:
                      () => _showAddUserForm(
                        initialRole:
                            _topNav == AdminTopNav.mentor
                                ? UserRole.mentor
                                : UserRole.santri,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _shouldShowBottomAddAction() {
    return (_topNav == AdminTopNav.santri &&
            _santriSeg == AdminSantriSeg.direktori) ||
        (_topNav == AdminTopNav.mentor &&
            _mentorSeg == AdminMentorSeg.direktori);
  }

  int _actualNavIndex() {
    switch (_topNav) {
      case AdminTopNav.overview:
        return 0;
      case AdminTopNav.santri:
        return 1;
      case AdminTopNav.mentor:
        return 2;
      case AdminTopNav.sistem:
        return 3;
    }
  }

  void _handleNavTap(int i) {
    switch (i) {
      case 0:
        _navigate('Overview');
        break;
      case 1:
        if (_topNav != AdminTopNav.santri) {
          _navigate('Direktori Santri');
        }
        break;
      case 2:
        if (_topNav != AdminTopNav.mentor) {
          _navigate('Direktori Mentor');
        }
        break;
      case 3:
        if (_topNav != AdminTopNav.sistem) {
          _navigate('Pengaturan');
        }
        break;
    }
  }

  // ─── Segment Tab Bar ──────────────────────────────────────────────────────

  List<Widget> _buildSegmentSlivers(Color accentColor, bool isDark) {
    if (_topNav == AdminTopNav.overview) return [];

    List<_TabItem> tabs;
    String activeValue;

    switch (_topNav) {
      case AdminTopNav.santri:
        tabs = [
          const _TabItem('Direktori Santri', 'Direktori'),
          const _TabItem('Rekapitulasi Ibadah', 'Rekap Ibadah'),
        ];
        activeValue =
            _santriSeg == AdminSantriSeg.rekapitulasi
                ? 'Rekapitulasi Ibadah'
                : 'Direktori Santri';
        break;
      case AdminTopNav.mentor:
        tabs = [
          const _TabItem('Direktori Mentor', 'Direktori'),
          const _TabItem('Santri Binaan', 'Binaan'),
          const _TabItem('Monitoring', 'Monitoring'),
        ];
        activeValue =
            _mentorSeg == AdminMentorSeg.direktori
                ? 'Direktori Mentor'
                : _mentorSeg == AdminMentorSeg.binaan
                ? 'Santri Binaan'
                : 'Monitoring';
        break;
      case AdminTopNav.sistem:
        tabs = [
          const _TabItem('Pengaturan', 'Pengaturan'),
          const _TabItem('Hierarki & Akses', 'Hierarki'),
        ];
        activeValue =
            _sistemSeg == AdminSistemSeg.hierarki
                ? 'Hierarki & Akses'
                : 'Pengaturan';
        break;
      case AdminTopNav.overview:
        return [];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
        sliver: SliverToBoxAdapter(
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.divider(isDark), width: 1),
              ),
            ),
            child: Row(
              children:
                  tabs.map((tab) {
                    final isActive = tab.value == activeValue;
                    return Padding(
                      padding: const EdgeInsets.only(right: 24),
                      child: GestureDetector(
                        onTap: () => _navigate(tab.value),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOutCubic,
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color:
                                    isActive ? accentColor : Colors.transparent,
                                width: 2.5,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 10,
                            ),
                            child: Text(
                              tab.label,
                              style: AppTypography.bodyMedium(
                                isDark: isDark,
                              ).copyWith(
                                fontWeight:
                                    isActive
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                color:
                                    isActive
                                        ? AppColors.textPrimary(isDark)
                                        : AppColors.textTertiary(isDark),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
            ),
          ),
        ),
      ),
    ];
  }

  // ─── Active Slivers Router ────────────────────────────────────────────────

  List<Widget> _buildActiveSlivers(
    BuildContext context,
    AdminLoaded state,
    bool isDark,
    Color accentColor,
    bool isDesktop,
  ) {
    switch (_topNav) {
      case AdminTopNav.overview:
        return buildAdminOverviewSlivers(
          context: context,
          state: state,
          isDark: isDark,
          accentColor: accentColor,
          isDesktop: isDesktop,
          onMenuSelected: _navigate,
          onAddUser: () => _showAddUserForm(),
          onExportPdf: () => _exportAdminReport(context, state),
        );

      case AdminTopNav.santri:
        if (_santriSeg == AdminSantriSeg.rekapitulasi) {
          return buildAdminRekapitulasiSlivers(
            state: state,
            isDark: isDark,
            accentColor: accentColor,
            isDesktop: isDesktop,
          );
        }
        return buildRegisteredSantriDirectorySlivers(
          context: context,
          state: state,
          isDark: isDark,
          accentColor: accentColor,
          isDesktop: isDesktop,
          searchController: _santriSearchController,
        );

      case AdminTopNav.mentor:
        switch (_mentorSeg) {
          case AdminMentorSeg.direktori:
            return buildAdminDirektoriMentorSlivers(
              context: context,
              state: state,
              isDark: isDark,
              accentColor: accentColor,
              isDesktop: isDesktop,
              onMenuSelected: _navigate,
              searchController: _mentorSearchController,
            );
          case AdminMentorSeg.binaan:
            return buildAdminSantriBinaanSlivers(
              context: context,
              isDark: isDark,
              accentColor: accentColor,
              onMenuSelected: _navigate,
            );
          case AdminMentorSeg.monitoring:
            return buildAdminMonitoringMentorSlivers(
              context: context,
              state: state,
              isDark: isDark,
              accentColor: accentColor,
              isDesktop: isDesktop,
              onMenuSelected: _navigate,
            );
        }

      case AdminTopNav.sistem:
        if (_sistemSeg == AdminSistemSeg.hierarki) {
          return buildAdminHierarkiSlivers(
            context: context,
            isDark: isDark,
            accentColor: accentColor,
            isDesktop: isDesktop,
            onMenuSelected: _navigate,
          );
        }
        return buildAdminSettingsSlivers(
          context: context,
          isDark: isDark,
          accentColor: accentColor,
          isDesktop: isDesktop,
          pondokName: pondokName,
          pondokAddress: pondokAddress,
          pondokContact: pondokContact,
          onMenuSelected: _navigate,
        );
    }
  }

  void _exportAdminReport(BuildContext context, AdminLoaded state) {
    final accessState = context.read<AccessCubit>().state;
    if (!accessState.adminCanExportData) {
      AppPopup.info(context, 'Izin ekspor data admin sedang dinonaktifkan.');
      return;
    }

    PdfGenerator.generateAdminReport(
      santris: state.santris,
      mentors: state.allMentors,
      context: context,
      pondokName: pondokName.value,
      pondokAddress: pondokAddress.value,
      pondokContact: pondokContact.value,
    );
  }

  // ─── Helper Builders ──────────────────────────────────────────────────────

  void _showAddUserForm({UserRole initialRole = UserRole.santri}) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder:
          (_) => BlocProvider.value(
            value: context.read<AdminCubit>(),
            child: AddUserFormDialog(initialRole: initialRole),
          ),
    );
  }

  Widget _buildProfileMenu(bool isDark, Color accentColor) {
    return PopupMenuButton<String>(
      tooltip: '',
      offset: const Offset(0, 50),
      onSelected: (value) {
        if (value == 'logout') {
          showDialog(
            context: context,
            barrierColor: Colors.black.withValues(alpha: 0.8),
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
          pushSolariumPage(context, const AppPreferencesPage());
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
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: accentColor.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: CircleAvatar(
          radius: 16,
          backgroundColor: accentColor.withValues(alpha: 0.1),
          child: Text(
            'AP',
            style: AppTypography.labelSmall(color: accentColor),
          ),
        ),
      ),
    );
  }

  SliverPadding _buildBannerSliver(
    AdminLoaded state,
    bool isDark,
    Color accentColor,
    bool isDesktop,
  ) {
    final unassignedCount = _unassignedSantriCount(state);

    return SliverPadding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 32 : 16,
        vertical: 12,
      ),
      sliver: SliverToBoxAdapter(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.accentSurface(accentColor, isDark),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.accentBorder(accentColor, isDark),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.info_outline_rounded,
                  color: accentColor,
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '$unassignedCount santri belum memiliki pembimbing dan perlu penugasan mentor.',
                  style: AppTypography.bodySmall(isDark: isDark),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => setState(() => _bannerDismissed = true),
                child: Icon(
                  Icons.close_rounded,
                  color: AppColors.textCaption(isDark),
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _unassignedSantriCount(AdminLoaded state) {
    final mentorIds = state.allMentors.map((mentor) => mentor.id).toSet();
    return state.santris
        .where(
          (santri) =>
              santri.mentorId == null || !mentorIds.contains(santri.mentorId),
        )
        .length;
  }
}

/// Tab item model for the underline tab bar.
class _TabItem {
  final String value;
  final String label;
  const _TabItem(this.value, this.label);
}

class _AdminBottomAddAction extends StatelessWidget {
  const _AdminBottomAddAction({
    required this.isVisible,
    required this.isDark,
    required this.accentColor,
    required this.onPressed,
  });

  final bool isVisible;
  final bool isDark;
  final Color accentColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !isVisible,
      child: ExcludeSemantics(
        excluding: !isVisible,
        child: AnimatedSlide(
          offset: isVisible ? Offset.zero : const Offset(0, 0.7),
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          child: AnimatedScale(
            scale: isVisible ? 1 : 0.82,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            child: AnimatedOpacity(
              opacity: isVisible ? 1 : 0,
              duration: const Duration(milliseconds: 180),
              child: Tooltip(
                message: isVisible ? 'Tambah' : '',
                child: Material(
                  type: MaterialType.circle,
                  color: accentColor,
                  shadowColor: accentColor.withValues(
                    alpha: isDark ? 0.38 : 0.24,
                  ),
                  elevation: isVisible ? 10 : 0,
                  child: InkWell(
                    onTap: onPressed,
                    customBorder: const CircleBorder(),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(
                        Icons.add_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
