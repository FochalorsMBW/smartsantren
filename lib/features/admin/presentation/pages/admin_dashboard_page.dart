import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:google_fonts/google_fonts.dart';

import 'package:easy_debounce/easy_debounce.dart';

import 'package:fl_chart/fl_chart.dart';

import '../../../auth/presentation/cubit/auth_cubit.dart';

import 'package:smartsantren/core/utils/pdf_generator.dart';

import 'package:smartsantren/core/theme/theme_cubit.dart';

import 'package:smartsantren/core/widgets/solarium_background.dart';

import 'package:smartsantren/core/widgets/solarium_card.dart';

import 'package:smartsantren/core/widgets/solarium_avatar.dart';

import '../../../auth/data/models/user_model.dart';

import '../../../mentor/presentation/pages/mentor_settings_page.dart';

import '../cubit/admin_cubit.dart';

import 'santri_management_screen.dart';

import 'package:smartsantren/features/admin/presentation/registered_santri_directory_slivers.dart';

import '../widgets/add_user_form.dart';

import '../widgets/admin_common_widgets.dart';

import '../widgets/mentor_list_item.dart';

import 'edit_mentor_screen.dart';

import '../../../../core/widgets/logout_confirmation_dialog.dart';

import '../../../profile/presentation/pages/profile_settings_page.dart';

import '../../../notifications/presentation/widgets/notification_button.dart';

import 'package:smartsantren/core/access/access_cubit.dart';

import '../../../../core/widgets/maintenance_mode_dialog.dart';

import 'package:curved_navigation_bar/curved_navigation_bar.dart';enum AdminTopNav { overview, santri, mentor, sistem }

enum AdminSantriSeg { direktori, rekapitulasi }

enum AdminMentorSeg { direktori, binaan, performa }

enum AdminSistemSeg { pengaturan, hierarki }

/// Admin Dashboard UI Solarium Design System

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

  final ValueNotifier<String> pondokName = ValueNotifier<String>(
    'Pondok Pesantren SmartSantren',
  );

  late final TextEditingController _santriSearchController;

  @override
  void initState() {
    super.initState();

    _santriSearchController = TextEditingController();
  }

  @override
  void dispose() {
    _santriSearchController.dispose();

    pondokName.dispose();

    super.dispose();
  }

  void _navigate(String menu) {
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

        case 'Performa':
          _topNav = AdminTopNav.mentor;

          _mentorSeg = AdminMentorSeg.performa;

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
  }

  @override
  Widget build(BuildContext context) {
    return _AdminDashboardView(
      topNav: _topNav,
      santriSeg: _santriSeg,
      mentorSeg: _mentorSeg,
      sistemSeg: _sistemSeg,
      onMenuSelected: _navigate,
      pondokName: pondokName,
      santriSearchController: _santriSearchController,
      bannerDismissed: _bannerDismissed,
      onDismissBanner: () => setState(() => _bannerDismissed = true),
    );
  }
}

class _AdminDashboardView extends StatelessWidget {
  final AdminTopNav topNav;

  final AdminSantriSeg santriSeg;

  final AdminMentorSeg mentorSeg;

  final AdminSistemSeg sistemSeg;

  final ValueChanged<String> onMenuSelected;

  final ValueNotifier<String> pondokName;

  final TextEditingController santriSearchController;

  final bool bannerDismissed;

  final VoidCallback onDismissBanner;

  _AdminDashboardView({
    required this.topNav,
    required this.santriSeg,
    required this.mentorSeg,
    required this.sistemSeg,
    required this.onMenuSelected,
    required this.pondokName,
    required this.santriSearchController,
    required this.bannerDismissed,
    required this.onDismissBanner,
  });

  bool _hasAddButton() {
    return (topNav == AdminTopNav.santri && santriSeg == AdminSantriSeg.direktori) ||
           (topNav == AdminTopNav.mentor && mentorSeg == AdminMentorSeg.direktori);
  }

  int _actualNavIndex() {
    final hasAdd = _hasAddButton();
    switch (topNav) {
      case AdminTopNav.overview: return 0;
      case AdminTopNav.santri: return 1;
      case AdminTopNav.mentor: return hasAdd ? 3 : 2;
      case AdminTopNav.sistem: return hasAdd ? 4 : 3;
    }
  }

  int _navigationBarIndex() {
    switch (topNav) {
      case AdminTopNav.overview: return 0;
      case AdminTopNav.santri: return 1;
      case AdminTopNav.mentor: return 2;
      case AdminTopNav.sistem: return 3;
    }
  }
  List<Widget> _buildSegmentSlivers(
    BuildContext context,
    Color accentColor,
    bool isDark,
  ) {
    if (topNav == AdminTopNav.overview) return [];

    // NEW: Underline Tab Bar

    List<_TabItem> tabs;

    String activeValue;

    switch (topNav) {
      case AdminTopNav.santri:
        tabs = [
          _TabItem('Direktori Santri', 'Direktori'),
          _TabItem('Rekapitulasi Ibadah', 'Rekap Ibadah'),
        ];

        activeValue = santriSeg == AdminSantriSeg.rekapitulasi
            ? 'Rekapitulasi Ibadah'
            : 'Direktori Santri';

        break;

      case AdminTopNav.mentor:
        tabs = [
          _TabItem('Direktori Mentor', 'Direktori'),
          _TabItem('Santri Binaan', 'Binaan'),
          _TabItem('Performa', 'Performa'),
        ];

        activeValue = mentorSeg == AdminMentorSeg.direktori
            ? 'Direktori Mentor'
            : mentorSeg == AdminMentorSeg.binaan
                ? 'Santri Binaan'
                : 'Performa';

        break;

      case AdminTopNav.sistem:
        tabs = [
          _TabItem('Pengaturan', 'Pengaturan'),
          _TabItem('Hierarki & Akses', 'Hierarki'),
        ];

        activeValue = sistemSeg == AdminSistemSeg.hierarki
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
                bottom: BorderSide(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : Colors.black.withValues(alpha: 0.06),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: tabs.map((tab) {
                final isActive = tab.value == activeValue;

                return Padding(
                  padding: const EdgeInsets.only(right: 24),
                  child: GestureDetector(
                    onTap: () => onMenuSelected(tab.value),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutCubic,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: isActive ? accentColor : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 10),
                        child: Text(
                          tab.label,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight:
                                isActive ? FontWeight.w700 : FontWeight.w500,
                            color: isActive
                                ? (isDark ? Colors.white : Colors.black87)
                                : (isDark ? Colors.white38 : Colors.black38),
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

  void _showAddUserForm(
    BuildContext context, {
    UserRole initialRole = UserRole.santri,
  }) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (_) => BlocProvider.value(
        value: context.read<AdminCubit>(),
        child: AddUserFormDialog(initialRole: initialRole),
      ),
    );
  }

  Widget _buildSidebar(
    BuildContext context,
    bool isDark,
    Color accentColor,
    Function(String) onTap,
  ) {
    const slateDark = Color(0xFF1C1917);

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? slateDark.withValues(alpha: 0.5)
            : Colors.white.withValues(alpha: 0.7),
        border: Border(
          right: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.04)
                : Colors.black.withValues(alpha: 0.04),
          ),
        ),
      ),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // App Logo

          Padding(
            padding: const EdgeInsets.fromLTRB(24, 50, 24, 24),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [accentColor, accentColor.withValues(alpha: 0.7)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.school_rounded,
                      color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Text(
                  'SmartSantren',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: isDark ? Colors.white : Colors.black87,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),

          // Overview

          _buildDrawerItem(
            isDark: isDark,
            icon: Icons.grid_view_rounded,
            title: 'Overview',
            isActive: topNav == AdminTopNav.overview,
            onTap: () => onTap('Overview'),
            accentColor: accentColor,
          ),

          // Group: Direktori

          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 10),
            child: Text(
              'DIREKTORI',
              style: GoogleFonts.plusJakartaSans(
                color: isDark ? Colors.white24 : Colors.black26,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
          ),

          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.02)
                  : Colors.black.withValues(alpha: 0.015),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.03)
                    : Colors.black.withValues(alpha: 0.03),
              ),
            ),
            child: Column(
              children: [
                _buildDrawerItem(
                    isDark: isDark,
                    icon: Icons.people_alt_rounded,
                    title: 'Santri',
                    isActive: topNav == AdminTopNav.santri &&
                        santriSeg == AdminSantriSeg.direktori,
                    onTap: () => onTap('Direktori Santri'),
                    accentColor: accentColor),
                _buildDrawerItem(
                    isDark: isDark,
                    icon: Icons.analytics_rounded,
                    title: 'Rekap Ibadah',
                    isActive: topNav == AdminTopNav.santri &&
                        santriSeg == AdminSantriSeg.rekapitulasi,
                    onTap: () => onTap('Rekapitulasi Ibadah'),
                    accentColor: accentColor),
                _buildDrawerItem(
                    isDark: isDark,
                    icon: Icons.supervisor_account_rounded,
                    title: 'Mentor',
                    isActive: topNav == AdminTopNav.mentor &&
                        mentorSeg == AdminMentorSeg.direktori,
                    onTap: () => onTap('Direktori Mentor'),
                    accentColor: accentColor),
                _buildDrawerItem(
                    isDark: isDark,
                    icon: Icons.people_outline_rounded,
                    title: 'Binaan',
                    isActive: topNav == AdminTopNav.mentor &&
                        mentorSeg == AdminMentorSeg.binaan,
                    onTap: () => onTap('Santri Binaan'),
                    accentColor: accentColor),
                _buildDrawerItem(
                    isDark: isDark,
                    icon: Icons.auto_awesome_rounded,
                    title: 'Performa',
                    isActive: topNav == AdminTopNav.mentor &&
                        mentorSeg == AdminMentorSeg.performa,
                    onTap: () => onTap('Performa'),
                    accentColor: accentColor),
              ],
            ),
          ),

          // Group: Sistem

          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
            child: Text(
              'PENGATURAN',
              style: GoogleFonts.plusJakartaSans(
                color: isDark ? Colors.white24 : Colors.black26,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
          ),

          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.02)
                  : Colors.black.withValues(alpha: 0.015),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.03)
                    : Colors.black.withValues(alpha: 0.03),
              ),
            ),
            child: Column(
              children: [
                _buildDrawerItem(
                    isDark: isDark,
                    icon: Icons.tune_rounded,
                    title: 'Pengaturan',
                    isActive: topNav == AdminTopNav.sistem &&
                        sistemSeg == AdminSistemSeg.pengaturan,
                    onTap: () => onTap('Pengaturan'),
                    accentColor: accentColor),
                _buildDrawerItem(
                    isDark: isDark,
                    icon: Icons.account_tree_rounded,
                    title: 'Hierarki & Akses',
                    isActive: topNav == AdminTopNav.sistem &&
                        sistemSeg == AdminSistemSeg.hierarki,
                    onTap: () => onTap('Hierarki & Akses'),
                    accentColor: accentColor),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Logout

          _buildDrawerItem(
              isDark: isDark,
              icon: Icons.logout_rounded,
              title: 'Keluar',
              isActive: false,
              onTap: () {
                showDialog(
                  context: context,
                  builder: (ctx) => LogoutConfirmationDialog(
                    onConfirm: () => context.read<AuthCubit>().logout(),
                  ),
                );
              },
              accentColor: Colors.redAccent),

          // Footer: User badge

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.03)
                    : Colors.black.withValues(alpha: 0.02),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.04)
                      : Colors.black.withValues(alpha: 0.04),
                ),
              ),
              child: Row(
                children: [
                  SolariumAvatar(
                    size: 32,
                    name: 'Admin Pusat',
                    isDark: isDark,
                    accentColor: accentColor,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Admin Pusat',
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isDark ? Colors.white : Colors.black87)),
                        Text('Super Admin',
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color:
                                    isDark ? Colors.white38 : Colors.black38)),
                      ],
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

  List<Widget> _buildActiveSlivers(
    BuildContext context,
    AdminLoaded state,
    bool isDark,
    Color accentColor,
    bool isDesktop,
    TextEditingController santriSearchController,
  ) {
    switch (topNav) {
      case AdminTopNav.overview:
        return _buildOverviewSlivers(
          context,
          state,
          isDark,
          accentColor,
          isDesktop,
        );

      case AdminTopNav.santri:
        if (santriSeg == AdminSantriSeg.rekapitulasi) {
          return _buildRekapitulasiSlivers(
            context,
            state,
            isDark,
            accentColor,
            isDesktop,
          );
        }

        return _buildDaftarRegistrasiSlivers(
          context,
          state,
          isDark,
          accentColor,
          isDesktop,
          santriSearchController,
        );

      case AdminTopNav.mentor:
        switch (mentorSeg) {
          case AdminMentorSeg.direktori:
            return _buildDirektoriMentorSlivers(
              context,
              state,
              isDark,
              accentColor,
              isDesktop,
            );

          case AdminMentorSeg.binaan:
            return _buildSantriBinaanSlivers(
              context,
              state,
              isDark,
              accentColor,
              isDesktop,
            );

          case AdminMentorSeg.performa:
            return _buildPerformaMentorSlivers(
              context,
              state,
              isDark,
              accentColor,
              isDesktop,
            );
        }

      case AdminTopNav.sistem:
        if (sistemSeg == AdminSistemSeg.hierarki) {
          return _buildHierarkiAksesSlivers(
            context,
            isDark,
            accentColor,
            isDesktop,
          );
        }

        return _buildSettingsSlivers(
          context,
          state,
          isDark,
          accentColor,
          isDesktop,
        );
    }
  }

  List<Widget> _buildOverviewSlivers(
    BuildContext context,
    AdminLoaded state,
    bool isDark,
    Color accentColor,
    bool isDesktop,
  ) {
    final accessState = context.watch<AccessCubit>().state;

    final isMaintenance = accessState.maintenanceMode;

    final totalPengguna =
        state.totalAdminCount + state.totalMentorCount + state.totalSantriCount;

    return [
      if (isMaintenance)
        SliverToBoxAdapter(
          child: Container(
            margin: EdgeInsets.fromLTRB(
                isDesktop ? 32 : 16, 16, isDesktop ? 32 : 16, 0),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: isDark ? 0.08 : 0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.amber.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.warning_amber_rounded,
                      color: Colors.amber, size: 18),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Mode Perawatan Aktif',
                          style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.amber)),
                      Text('Akses Santri & Mentor saat ini dibatasi.',
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.amber.withValues(alpha: 0.7))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

      // BENTO GRID STATS

      SliverPadding(
        padding: EdgeInsets.fromLTRB(
            isDesktop ? 32 : 16, 20, isDesktop ? 32 : 16, 0),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Dashboard',
                  style: GoogleFonts.inter(
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                      color: isDark ? Colors.white : Colors.black87,
                      letterSpacing: -0.5)),

              const SizedBox(height: 16),

              isDesktop
                  ? Row(
                      key: const ValueKey('bento_desktop'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                            flex: 3,
                            child: _buildBentoCard(
                              title: 'Total Santri',
                              value: state.totalSantriCount.toString(),
                              subtitle: 'Terdaftar aktif',
                              icon: Icons.people_alt_rounded,
                              color: accentColor,
                              isDark: isDark,
                              isFeatured: true,
                              onTap: () => onMenuSelected('Direktori Santri'),
                            )),
                        const SizedBox(width: 12),
                        Expanded(
                            flex: 2,
                            child: Column(children: [
                              _buildBentoCard(
                                  title: 'Mentor',
                                  value: state.totalMentorCount.toString(),
                                  icon: Icons.supervisor_account_rounded,
                                  color: accentColor,
                                  isDark: isDark,
                                  onTap: () =>
                                      onMenuSelected('Direktori Mentor')),
                              const SizedBox(height: 12),
                              Row(children: [
                                Expanded(
                                    child: _buildBentoCard(
                                        title: 'Admin',
                                        value: state.totalAdminCount.toString(),
                                        icon: Icons.shield_rounded,
                                        color: Colors.orange,
                                        isDark: isDark,
                                        compact: true)),
                                const SizedBox(width: 12),
                                Expanded(child:
                                    BlocBuilder<AccessCubit, AccessState>(
                                  builder: (ctx, aState) {
                                    final m = aState.maintenanceMode;

                                    return _buildBentoCard(
                                        title: 'Sistem',
                                        value: m ? '!' : 'OK',
                                        icon: m
                                            ? Icons.construction_rounded
                                            : Icons.check_circle_rounded,
                                        color: m ? Colors.amber : accentColor,
                                        isDark: isDark,
                                        compact: true);
                                  },
                                )),
                              ]),
                            ])),
                      ],
                    )
                  : Column(
                      key: const ValueKey('bento_mobile'),
                      children: [
                        _buildBentoCard(
                            title: 'Total Santri',
                            value: state.totalSantriCount.toString(),
                            subtitle: 'Terdaftar aktif',
                            icon: Icons.people_alt_rounded,
                            color: accentColor,
                            isDark: isDark,
                            isFeatured: true,
                            onTap: () => onMenuSelected('Direktori Santri')),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildBentoCard(
                                  title: 'Mentor',
                                  value: state.totalMentorCount.toString(),
                                  icon: Icons.supervisor_account_rounded,
                                  color: accentColor,
                                  isDark: isDark,
                                  compact: true,
                                  onTap: () =>
                                      onMenuSelected('Direktori Mentor')),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildBentoCard(
                                  title: 'Admin',
                                  value: state.totalAdminCount.toString(),
                                  icon: Icons.shield_rounded,
                                  color: Colors.orange,
                                  isDark: isDark,
                                  compact: true),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        BlocBuilder<AccessCubit, AccessState>(
                          builder: (ctx, aState) {
                            final m = aState.maintenanceMode;

                            return _buildBentoCard(
                                title: 'Sistem',
                                value: m ? 'Off' : 'Aktif',
                                icon: m
                                    ? Icons.construction_rounded
                                    : Icons.check_circle_rounded,
                                color: m ? Colors.amber : accentColor,
                                isDark: isDark,
                                compact: true);
                          },
                        ),
                      ],
                    ),

              const SizedBox(height: 28),

              // QUICK ACTION PILLS

              Text('Aksi Cepat',
                  style: GoogleFonts.inter(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: isDark ? Colors.white70 : Colors.black54)),

              const SizedBox(height: 12),

              Wrap(spacing: 10, runSpacing: 10, children: [
                _buildActionPill(
                    icon: Icons.person_add_rounded,
                    label: 'Pendaftaran',
                    color: accentColor,
                    isDark: isDark,
                    onTap: () => _showAddUserForm(context)),
                _buildActionPill(
                    icon: Icons.ios_share_rounded,
                    label: 'Export PDF',
                    color: accentColor,
                    isDark: isDark,
                    onTap: () => PdfGenerator.generateAdminReport(
                        santris: state.santris,
                        mentors: state.allMentors,
                        context: context)),
                _buildActionPill(
                    icon: Icons.tune_rounded,
                    label: 'Pengaturan',
                    color: Colors.orange,
                    isDark: isDark,
                    onTap: () => onMenuSelected('Pengaturan')),
              ]),

              const SizedBox(height: 28),

              // QUEUE SECTION

              Row(children: [
                Text('Antrian Pendaftaran',
                    style: GoogleFonts.inter(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: isDark ? Colors.white70 : Colors.black54)),
                const Spacer(),
                GestureDetector(
                  onTap: () => onMenuSelected('Direktori Santri'),
                  child: Text('Lihat semua ->',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: accentColor)),
                ),
              ]),

              const SizedBox(height: 12),

              SizedBox(
                height: 140,
                child: ListView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    children: [
                      _buildQueueCard('Fulan bin Fulan', 'Santri', '2 jam',
                          accentColor, isDark),
                      const SizedBox(width: 12),
                      _buildQueueCard(
                          'Abdullah', 'Santri', '5 jam', accentColor, isDark),
                      const SizedBox(width: 12),
                      _buildQueueCard('Fatimah', 'Mentor', 'Kemarin',
                          Colors.orange, isDark),
                    ]),
              ),

              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    ];
  }

  // --- NEW HELPER: Bento Grid Card ---

  Widget _buildBentoCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required bool isDark,
    String? subtitle,
    bool isFeatured = false,
    bool compact = false,
    VoidCallback? onTap,
  }) {
    final h = isFeatured
        ? 200.0
        : compact
            ? 150.0
            : 170.0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: h,
        padding: EdgeInsets.all(compact ? 14 : 20),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.black.withValues(alpha: 0.04),
          ),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(compact ? 6 : 10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(compact ? 8 : 12),
                  ),
                  child: Icon(icon, color: color, size: compact ? 16 : 20),
                ),
                const Spacer(),
                if (onTap != null)
                  Icon(Icons.arrow_outward_rounded,
                      size: compact ? 12 : 14,
                      color: isDark ? Colors.white24 : Colors.black26),
              ],
            ),
            if (!compact) const Spacer(),
            if (compact) const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w800,
                    fontSize: isFeatured
                        ? 48
                        : compact
                            ? 22
                            : 28,
                    height: 1.0,
                    color: isDark ? Colors.white : Colors.black87,
                    letterSpacing: -1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null) ...[
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(subtitle,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.white38 : Colors.black38,
                        )),
                  ),
                ],
              ],
            ),
            SizedBox(height: compact ? 2 : 4),
            Text(title,
                style: GoogleFonts.plusJakartaSans(
                    fontSize: compact ? 11 : 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white54 : Colors.black45),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  // --- NEW HELPER: Glass Pill Action Button ---

  Widget _buildActionPill({
    required IconData icon,
    required String label,
    required Color color,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isDark
              ? color.withValues(alpha: 0.08)
              : color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(40),
          border: Border.all(
            color: color.withValues(alpha: isDark ? 0.15 : 0.12),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 8),
            Text(label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color,
                )),
          ],
        ),
      ),
    );
  }

  // NEW HELPER: Horizontal Queue Card

  Widget _buildQueueCard(
    String name,
    String type,
    String time,
    Color color,
    bool isDark,
  ) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.04),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: color.withValues(alpha: 0.1),
                child: Text(
                  name.isNotEmpty ? name[0] : '?',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(type,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: color,
                    )),
              ),
            ],
          ),
          const Spacer(),
          Text(
            name,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : Colors.black87,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(time,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white30 : Colors.black38,
              )),
        ],
      ),
    );
  }

  // NEW HELPER: Hero Badge (compact inline stat)

  Widget _buildHeroBadge(String value, String label, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark
            ? color.withValues(alpha: 0.1)
            : color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: isDark ? 0.15 : 0.1),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: color,
              )),
          const SizedBox(width: 4),
          Text(label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white54 : Colors.black38,
              )),
        ],
      ),
    );
  }

  List<Widget> _buildDaftarRegistrasiSlivers(
    BuildContext context,
    AdminLoaded state,
    bool isDark,
    Color accentColor,
    bool isDesktop,
    TextEditingController santriSearchController,
  ) {
    return buildRegisteredSantriDirectorySlivers(
      context: context,
      state: state,
      isDark: isDark,
      accentColor: accentColor,
      isDesktop: isDesktop,
      searchController: santriSearchController,
    );
  }

  List<Widget> _buildRekapitulasiSlivers(
    BuildContext context,
    AdminLoaded state,
    bool isDark,
    Color accentColor,
    bool isDesktop,
  ) {
    return [
      SliverPadding(
        padding: const EdgeInsets.all(24),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Analitik Eksekutif',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Visualisasi performa akademik dan kedisiplinan santri.',
                style: GoogleFonts.plusJakartaSans(
                  color: isDark ? Colors.white60 : Colors.black54,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),
              SolariumCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        _buildSummaryMetric(
                          'Efisiensi Hafalan',
                          '84%',
                          accentColor,
                          isDark,
                        ),
                        _buildSummaryMetric(
                          'Kehadiran Sholat',
                          '96%',
                          Colors.green,
                          isDark,
                        ),
                        _buildSummaryMetric(
                          'Rating Mentor',
                          '4.8',
                          Colors.amber,
                          isDark,
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      height: 200,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: 100,
                          barTouchData: BarTouchData(
                            enabled: !isDesktop,
                            touchTooltipData: BarTouchTooltipData(
                              getTooltipItem: (
                                group,
                                groupIndex,
                                rod,
                                rodIndex,
                              ) {
                                final labels = [
                                  'Sen',
                                  'Sel',
                                  'Rab',
                                  'Kam',
                                  'Jum',
                                  'Sab',
                                  'Min',
                                ];

                                final types = ['Hafalan', 'Sholat', 'Tadarus'];

                                return BarTooltipItem(
                                  '${labels[groupIndex]}\n${types[rodIndex]}: ${rod.toY.toInt()}%',
                                  const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                );
                              },
                            ),
                          ),
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  const days = [
                                    'Sen',
                                    'Sel',
                                    'Rab',
                                    'Kam',
                                    'Jum',
                                    'Sab',
                                    'Min',
                                  ];

                                  if (value.toInt() >= 0 &&
                                      value.toInt() < days.length) {
                                    return Text(
                                      days[value.toInt()],
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: isDark
                                            ? Colors.white60
                                            : Colors.black54,
                                      ),
                                    );
                                  }

                                  return const SizedBox.shrink();
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 30,
                                getTitlesWidget: (value, meta) {
                                  if (value % 25 == 0) {
                                    return Text(
                                      '${value.toInt()}',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: isDark
                                            ? Colors.white38
                                            : Colors.black38,
                                      ),
                                    );
                                  }

                                  return const SizedBox.shrink();
                                },
                              ),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval: 25,
                            getDrawingHorizontalLine: (value) => FlLine(
                              color: isDark
                                  ? Colors.white10
                                  : Colors.grey.shade200,
                              strokeWidth: 1,
                            ),
                          ),
                          barGroups: [
                            _buildBarGroup(0, 85, 96, 70, isDark, accentColor),
                            _buildBarGroup(1, 78, 90, 65, isDark, accentColor),
                            _buildBarGroup(2, 90, 98, 80, isDark, accentColor),
                            _buildBarGroup(3, 82, 94, 72, isDark, accentColor),
                            _buildBarGroup(4, 88, 100, 85, isDark, accentColor),
                            _buildBarGroup(5, 75, 88, 60, isDark, accentColor),
                            _buildBarGroup(6, 92, 95, 90, isDark, accentColor),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  Widget _buildSummaryMetric(
    String label,
    String value,
    Color color,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            color: isDark ? Colors.white54 : Colors.black54,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 24,
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  BarChartGroupData _buildBarGroup(
    int x,
    double hafalan,
    double sholat,
    double tadarus,
    bool isDark,
    Color accentColor,
  ) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: hafalan,
          color: accentColor,
          width: 6,
          borderRadius: BorderRadius.circular(3),
        ),
        BarChartRodData(
          toY: sholat,
          color: Colors.green,
          width: 6,
          borderRadius: BorderRadius.circular(3),
        ),
        BarChartRodData(
          toY: tadarus,
          color: Colors.amber,
          width: 6,
          borderRadius: BorderRadius.circular(3),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final isDark = theme.brightness == Brightness.dark;

    // NEW: Slate + Emerald Color System

    // Solarium Design System
    const deepGreen = Color(0xFF1B5E20);
    const lightGreen = Color(0xFF81C784);
    const charcoal = Color(0xFF1C1917);
    const stoneDark = Color(0xFF292524);

    final accentColor = isDark ? lightGreen : deepGreen;

    final isDesktop = MediaQuery.of(context).size.width > 800;

    void handleMenuSelect(String menu) {
      onMenuSelected(menu);

      final scaffold = Scaffold.maybeOf(context);

      if (!isDesktop && (scaffold?.isDrawerOpen ?? false)) {
        Navigator.of(context).pop(); // close drawer
      }
    }

    return Scaffold(
      drawer: isDesktop
          ? null
          : Drawer(
              width: 280,
              backgroundColor: isDark ? const Color(0xFF1C1917) : Colors.white,
              child: _buildSidebar(context, isDark, accentColor, (menu) {
                handleMenuSelect(menu);
                Navigator.pop(context); // Close drawer
              }),
            ),
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      extendBody: true,
      bottomNavigationBar: isDesktop
          ? null
          : Builder(builder: (context) {
              final hasAdd = _hasAddButton();
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                switchInCurve: Curves.easeOutBack,
                switchOutCurve: Curves.easeOutCubic,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.9, end: 1.0).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: CurvedNavigationBar(
                  key: ValueKey('admin_nav_${hasAdd ? 5 : 4}'),
                  index: _actualNavIndex(),
                  backgroundColor: Colors.transparent,
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                buttonBackgroundColor: accentColor,
                animationDuration: const Duration(milliseconds: 300),
                animationCurve: Curves.easeInOutQuart,
                onTap: (i) {
                  // Jika tombol (+) ditekan, tampilkan popup overlay (Tidak memindahkan tab)
                  if (hasAdd && i == 2) {
                    // Karena paket curved_navigation_bar memaksa berpindah indeks di internalnya saat onTap,
                    // Kita kembalikan ke indeks yang sesungguhnya _actualNavIndex() tanpa mengubah state luar
                    final currentActualIndex = _actualNavIndex();
                    // Kita abaikan perubahan internal karena ValueKey akan merebuild saat setState parent dipanggil,
                    // Tapi jika tidak di-setState, tab akan tersangkut.
                    // Solusi: Kita panggil setState dummy atau andalkan _actualNavIndex yang sekarang.
                    // Cara teraman: Langsung tampilkan modal. Waktu tertutup tidak ada animasi balik unless rebuilt.
                    _showAddUserForm(
                      context,
                      initialRole: topNav == AdminTopNav.mentor
                          ? UserRole.mentor
                          : UserRole.santri,
                    );
                    
                    // Kembalikan nav bar ke item sebelumnya dengan memanggil onMenuSelected dengan menu yang sedang aktif
                    // Ini memicu setState dan ValueKey mungkin tidak merebuild (karena length sama), namun akan meneruskan _actualNavIndex().
                    final activeMenu = topNav == AdminTopNav.santri ? 'Direktori Santri' : 'Direktori Mentor';
                    Future.delayed(const Duration(milliseconds: 100), () {
                      handleMenuSelect(activeMenu);
                    });
                    
                    return;
                  }

                  // Pemetaan index standar jika tidak menekan tombol tambah
                  int logicalIndex = i;
                  if (hasAdd && i > 2) {
                    logicalIndex = i - 1; // Geser kembali untuk mencocokan dengan 0..3 standard array
                  }

                  switch (logicalIndex) {
                    case 0:
                      handleMenuSelect('Overview');
                      break;
                    case 1:
                      if (topNav != AdminTopNav.santri) handleMenuSelect('Direktori Santri');
                      break;
                    case 2:
                      if (topNav != AdminTopNav.mentor) handleMenuSelect('Direktori Mentor');
                      break;
                    case 3:
                      if (topNav != AdminTopNav.sistem) handleMenuSelect('Pengaturan');
                      break;
                  }
                },
                items: List.generate(hasAdd ? 5 : 4, (index) {
                  final isActive = _actualNavIndex() == index;
                  
                  if (hasAdd && index == 2) {
                    return Icon(
                      Icons.add_rounded,
                      size: 32,
                      color: isActive
                          ? (isDark ? Colors.black87 : Colors.white)
                          : (isDark ? Colors.white : Colors.black87), // Tombol add sedikit lebih tebal/cerah
                    );
                  }

                  int readIndex = index;
                  if (hasAdd && index > 2) readIndex -= 1;

                  final ic = [
                    Icons.grid_view_rounded,
                    Icons.people_rounded,
                    Icons.supervisor_account_rounded,
                    Icons.tune_rounded,
                  ][readIndex];
                  
                  return Icon(
                    ic,
                    size: 28,
                    color: isActive
                        ? (isDark ? Colors.black87 : Colors.white)
                        : (isDark ? Colors.white54 : Colors.black54),
                  );
                }),
              ),
            );
            }),
      body: SolariumBackground(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sidebar Nav: Smooth Width Animation

            AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOutQuart,
              width: isDesktop ? 260 : 0,
              decoration: const BoxDecoration(color: Colors.transparent),
              clipBehavior: Clip.antiAlias,
              child: OverflowBox(
                minWidth: 0,
                maxWidth: 260,
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 260,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    transitionBuilder: (child, anim) => FadeTransition(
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
                    child: isDesktop
                        ? KeyedSubtree(
                            key: const ValueKey('sidebar_active'),
                            child: _buildSidebar(
                                context, isDark, accentColor, handleMenuSelect),
                          )
                        : const SizedBox.shrink(key: ValueKey('sidebar_none')),
                  ),
                ),
              ),
            ),

            // Main Content Area

            Expanded(
              child: BlocBuilder<AdminCubit, AdminState>(
                builder: (context, state) {
                  if (state is AdminLoading || state is AdminInitial) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state is AdminLoaded) {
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
                          if (topNav == AdminTopNav.santri &&
                              santriSeg == AdminSantriSeg.direktori) {
                            if (!state.isLoadingMore &&
                                !state.hasReachedMax &&
                                scrollInfo.metrics.pixels >=
                                    scrollInfo.metrics.maxScrollExtent - 200) {
                              context.read<AdminCubit>().loadMore();
                            }
                          }

                          return false;
                        },
                        child: CustomScrollView(
                          key: ValueKey(
                            '${topNav}_${santriSeg}_${mentorSeg}_${sistemSeg}',
                          ),
                          slivers: [
                            // NEW: Compact Command Panel Hero

                            SliverAppBar(
                              pinned: true,
                              expandedHeight: isDesktop ? 130 : 200,
                              backgroundColor:
                                  isDark ? charcoal : const Color(0xFFF8FAFC),
                              foregroundColor:
                                  isDark ? Colors.white : Colors.black87,
                              surfaceTintColor: Colors.transparent,
                              automaticallyImplyLeading: !isDesktop,
                              leadingWidth: isDesktop ? 0 : 56,
                              actions: [
                                const NotificationButton(),
                                IconButton(
                                  icon: Icon(
                                    Icons.picture_as_pdf_rounded,
                                    color: isDark
                                        ? Colors.white70
                                        : Colors.black54,
                                    size: 20,
                                  ),
                                  tooltip: '',
                                  onPressed: () =>
                                      PdfGenerator.generateAdminReport(
                                    santris: state.santris,
                                    mentors: state.allMentors,
                                    context: context,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                PopupMenuButton<String>(
                                  tooltip: '',
                                  offset: const Offset(0, 50),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  onSelected: (value) {
                                    if (value == 'logout') {
                                      showDialog(
                                        context: context,
                                        barrierColor:
                                            Colors.black.withValues(alpha: 0.8),
                                        builder: (dCtx) =>
                                            LogoutConfirmationDialog(
                                          onConfirm: () => context
                                              .read<AuthCubit>()
                                              .logout(),
                                        ),
                                      );
                                    }

                                    if (value == 'profile') {
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const ProfileSettingsPage(),
                                          ));
                                    }

                                    if (value == 'app_settings') {
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const MentorSettingsPage(),
                                          ));
                                    }
                                  },
                                  itemBuilder: (ctx) => [
                                    PopupMenuItem(
                                      value: 'profile',
                                      child: Row(
                                        children: [
                                          Icon(Icons.person_outline,
                                              size: 20, color: accentColor),
                                          const SizedBox(width: 12),
                                          Text('Profil Saya',
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                      fontSize: 14)),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'app_settings',
                                      child: Row(
                                        children: [
                                          Icon(Icons.tune_rounded,
                                              size: 20, color: accentColor),
                                          const SizedBox(width: 12),
                                          Text('Pengaturan',
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                      fontSize: 14)),
                                        ],
                                      ),
                                    ),
                                    const PopupMenuDivider(),
                                    PopupMenuItem(
                                      value: 'logout',
                                      child: Row(
                                        children: [
                                          const Icon(Icons.logout_rounded,
                                              size: 20,
                                              color: Colors.redAccent),
                                          const SizedBox(width: 12),
                                          Text('Log Out',
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                fontSize: 14,
                                                color: Colors.redAccent,
                                                fontWeight: FontWeight.w600,
                                              )),
                                        ],
                                      ),
                                    ),
                                  ],
                                  child: Container(
                                    margin: const EdgeInsets.only(right: 8),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color:
                                            accentColor.withValues(alpha: 0.3),
                                        width: 2,
                                      ),
                                    ),
                                    child: CircleAvatar(
                                      radius: 16,
                                      backgroundColor:
                                          accentColor.withValues(alpha: 0.1),
                                      child: Text(
                                        'AP',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: accentColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                              flexibleSpace: FlexibleSpaceBar(
                                collapseMode: CollapseMode.pin,
                                background: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: isDark
                                          ? [charcoal, stoneDark]
                                          : [
                                              const Color(0xFFF0FDF4),
                                              const Color(0xFFECFDF5)
                                            ],
                                    ),
                                  ),
                                  child: SafeArea(
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                          24, 8, 24, 16),
                                      child: isDesktop
                                          ? Row(
                                              key: const ValueKey('hero_desktop'),
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.end,
                                                    children: [
                                                      Text(
                                                        "Assalamu'alaikum,",
                                                        style: GoogleFonts
                                                            .plusJakartaSans(
                                                          color: isDark
                                                              ? Colors.white54
                                                              : Colors.black45,
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        'Admin Pusat',
                                                        style:
                                                            GoogleFonts.inter(
                                                          color: isDark
                                                              ? Colors.white
                                                              : Colors.black87,
                                                          fontSize: 22,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          letterSpacing: -0.5,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                _buildHeroBadge(
                                                    '${state.totalSantriCount}',
                                                    'Santri',
                                                    accentColor,
                                                    isDark),
                                                const SizedBox(width: 8),
                                                _buildHeroBadge(
                                                    '${state.totalMentorCount}',
                                                    'Mentor',
                                                    accentColor,
                                                    isDark),
                                                const SizedBox(width: 8),
                                                _buildHeroBadge('ON', 'Aktif',
                                                    lightGreen, isDark),
                                              ],
                                            )
                                          : Column(
                                              key: const ValueKey('hero_mobile'),
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                Text(
                                                  "Assalamu'alaikum,",
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    color: isDark
                                                        ? Colors.white54
                                                        : Colors.black45,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  'Admin Pusat',
                                                  style: GoogleFonts.inter(
                                                    color: isDark
                                                        ? Colors.white
                                                        : Colors.black87,
                                                    fontSize: 24,
                                                    fontWeight: FontWeight.w800,
                                                    letterSpacing: -0.5,
                                                  ),
                                                ),
                                                const SizedBox(height: 12),
                                                Wrap(
                                                  spacing: 8,
                                                  runSpacing: 8,
                                                  children: [
                                                    _buildHeroBadge(
                                                        '${state.totalSantriCount}',
                                                        'Santri',
                                                        accentColor,
                                                        isDark),
                                                    _buildHeroBadge(
                                                        '${state.totalMentorCount}',
                                                        'Mentor',
                                                        accentColor,
                                                        isDark),
                                                    _buildHeroBadge(
                                                        'ON',
                                                        'Aktif',
                                                        lightGreen,
                                                        isDark),
                                                  ],
                                                ),
                                              ],
                                            ),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // Dismissible notification banner (below hero)

                            if (!bannerDismissed)
                              SliverPadding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: isDesktop ? 32 : 16,
                                  vertical: 12,
                                ),
                                sliver: SliverToBoxAdapter(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: accentColor.withValues(
                                          alpha: isDark ? 0.08 : 0.06),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color:
                                            accentColor.withValues(alpha: 0.12),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: accentColor.withValues(
                                                alpha: 0.12),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Icon(
                                              Icons.info_outline_rounded,
                                              color: accentColor,
                                              size: 16),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            '5 santri baru memerlukan penugasan mentor hari ini.',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              color: isDark
                                                  ? Colors.white70
                                                  : Colors.black54,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        GestureDetector(
                                          onTap: onDismissBanner,
                                          child: Icon(
                                            Icons.close_rounded,
                                            color: isDark
                                                ? Colors.white30
                                                : Colors.black26,
                                            size: 18,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                            // Segment tabs (Santri / Mentor / Sistem)

                            ..._buildSegmentSlivers(
                                context, accentColor, isDark),

                            // Content

                            ..._buildActiveSlivers(
                              context,
                              state,
                              isDark,
                              accentColor,
                              isDesktop,
                              santriSearchController,
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return const Center(child: Text('Terjadi Kesalahan'));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMentorFilterHeader(
    BuildContext context,
    AdminLoaded state,
    bool isDark,
    Color accentColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search Bar

        Container(
          height: 48,
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.black.withValues(alpha: 0.02),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.black.withValues(alpha: 0.05),
            ),
          ),
          child: TextField(
            textInputAction: TextInputAction.search,
            onChanged: (val) {
              EasyDebounce.debounce(
                'admin-mentor-search',
                const Duration(milliseconds: 400),
                () => context.read<AdminCubit>().searchUsersAndSantris(val),
              );
            },
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              color: isDark ? Colors.white : Colors.black87,
            ),
            decoration: InputDecoration(
              hintText: 'Cari nama mentor ',
              hintStyle: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: isDark ? Colors.white38 : Colors.black38,
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                size: 20,
                color: accentColor,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),

        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Gender Toggle
              SizedBox(
                width: 320,
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'Semua',
                      label: Text('Semua'),
                      icon: Icon(Icons.group_rounded, size: 14),
                    ),
                    ButtonSegment(
                      value: 'Ustadz',
                      label: Text('Ustadz'),
                      icon: Icon(Icons.person_rounded, size: 14),
                    ),
                    ButtonSegment(
                      value: 'Ustadzah',
                      label: Text('Ustadzah'),
                      icon: Icon(Icons.person_3_rounded, size: 14),
                    ),
                  ],
                  selected: {state.selectedGender},
                  onSelectionChanged: (Set<String> newSelection) {
                    context
                        .read<AdminCubit>()
                        .setGenderFilter(newSelection.first);
                  },
                  style: SegmentedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    selectedBackgroundColor: accentColor,
                    selectedForegroundColor: Colors.white,
                    textStyle: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: BorderSide(
                      color: isDark
                          ? Colors.white12
                          : Colors.black.withValues(alpha: 0.05),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Sort Toggle
              InkWell(
                onTap: () => context.read<AdminCubit>().toggleSortOrder(),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: accentColor.withValues(alpha: 0.15)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.swap_vert_rounded,
                          size: 16, color: accentColor),
                      const SizedBox(width: 6),
                      Text(
                        'Urut:',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white54 : Colors.black45,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        state.sortAscending ? 'A-Z' : 'Z-A',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: accentColor,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        state.sortAscending
                            ? Icons.arrow_downward_rounded
                            : Icons.arrow_upward_rounded,
                        size: 13,
                        color: accentColor,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildDirektoriMentorSlivers(
    BuildContext context,
    AdminLoaded state,
    bool isDark,
    Color accentColor,
    bool isDesktop,
  ) {
    final mentors =
        state.users.where((u) => u.role == UserRole.mentor).toList();

    return [
      SliverPadding(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 32 : 16,
          vertical: 16,
        ),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Filter & Search Row

              _buildMentorFilterHeader(context, state, isDark, accentColor),

              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Direktori Mentor',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w900,
                            fontSize: 26,
                            letterSpacing: -0.5,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Kelola profil dan penugasan mentor secara komprehensif.',
                          style: GoogleFonts.plusJakartaSans(
                            color: isDark ? Colors.white54 : Colors.black45,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Menampilkan ${mentors.length} mentor',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white54 : Colors.black45,
                          ),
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
      if (mentors.isEmpty)
        const SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: Text('Belum ada mentor terdaftar')),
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
                mentor: m,
                santriCount:
                    state.santris.where((s) => s.mentorId == m.id).length,
                isDark: isDark,
                accentColor: accentColor,
                isCompact: true,
                useSlidable: true,
                onEdit: () =>
                    _openEditMentorScreen(context, m, accentColor, isDark),
                onDelete: () => context.read<AdminCubit>().deleteUser(m.id),
              );
            }, childCount: mentors.length),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          sliver: SliverList.separated(
            itemCount: mentors.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final m = mentors[index];

              return SizedBox(
                height: 92,
                child: MentorListItem(
                  mentor: m,
                  santriCount:
                      state.santris.where((s) => s.mentorId == m.id).length,
                  isDark: isDark,
                  accentColor: accentColor,
                  isCompact: false,
                  useSlidable: false,
                  onEdit: () => _openEditMentorScreen(
                    context,
                    m,
                    accentColor,
                    isDark,
                  ),
                  onDelete: () => context.read<AdminCubit>().deleteUser(m.id),
                ),
              );
            },
          ),
        ),
    ];
  }

  Widget _infoChip(IconData icon, String label, Color color) {
    return Container(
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
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // SANTRI BINAAN (REFACTORED FROM PLOTTING)

  List<Widget> _buildSantriBinaanSlivers(
    BuildContext context,
    AdminLoaded state,
    bool isDark,
    Color accentColor,
    bool isDesktop,
  ) {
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
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Santri Binaan',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Kelola penugasan dan monitoring santri binaan.',
                style: GoogleFonts.plusJakartaSans(
                  color: isDark ? Colors.white60 : Colors.black54,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
      const SliverFillRemaining(
        hasScrollBody: true,
        child: SantriManagementScreen(),
      ),
    ];
  }

  // Unused helpers removed

  // PERFORMA MENTOR

  List<Widget> _buildPerformaMentorSlivers(
    BuildContext context,
    AdminLoaded state,
    bool isDark,
    Color accentColor,
    bool isDesktop,
  ) {
    final mentors =
        state.users.where((u) => u.role == UserRole.mentor).toList();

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
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Performa Mentor',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Rekap aktivitas & kehadiran sesi',
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
      if (mentors.isEmpty)
        const SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: Text('Belum ada data performa.')),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final mentor = mentors[index];

              const sesiCount = 12;

              const kehadiran = 92;

              const avgRating = 4.8;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SolariumCard(
                  margin: EdgeInsets.zero,
                  padding: const EdgeInsets.all(20),
                  enableBlur: true,
                  borderRadius: 24,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: accentColor.withValues(
                              alpha: 0.15,
                            ),
                            child: Text(
                              mentor.name[0],
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w700,
                                color: accentColor,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              mentor.name,
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          _infoChip(Icons.star, '$avgRating', Colors.amber),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _kpiBox(
                              'Sesi',
                              '$sesiCount',
                              Icons.calendar_today_rounded,
                              accentColor,
                              isDark,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _kpiBox(
                              'Presensi',
                              '$kehadiran%',
                              Icons.verified_user_rounded,
                              Colors.green,
                              isDark,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _kpiBox(
                              'Skor',
                              '$avgRating',
                              Icons.auto_awesome_rounded,
                              Colors.amber,
                              isDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        height: 8,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white10
                              : Colors.black.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: kehadiran / 100,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.green,
                                  Colors.greenAccent.withValues(alpha: 0.6),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(4),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.green.withValues(alpha: 0.3),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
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
            }, childCount: mentors.length),
          ),
        ),
    ];
  }

  Widget _kpiBox(
    String label,
    String value,
    IconData icon,
    Color color,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.03)
            : Colors.black.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 10),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white38 : Colors.black38,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required bool isDark,
    required IconData icon,
    required String title,
    required bool isActive,
    required VoidCallback onTap,
    required Color accentColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isActive
                ? accentColor.withValues(alpha: isDark ? 0.1 : 0.06)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              // Left accent bar

              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 3,
                height: isActive ? 20 : 0,
                decoration: BoxDecoration(
                  color: isActive ? accentColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              SizedBox(width: isActive ? 10 : 0),

              Icon(icon,
                  color: isActive
                      ? accentColor
                      : (isDark ? Colors.white38 : Colors.black38),
                  size: 18),

              const SizedBox(width: 12),

              Text(title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    color: isActive
                        ? (isDark ? Colors.white : Colors.black87)
                        : (isDark ? Colors.white54 : Colors.black54),
                  )),
            ],
          ),
        ),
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
      AdminField(Icons.email_outlined, 'Email Admin', m.email),
      AdminField(
        Icons.perm_identity_rounded,
        'NIP / ID Pegawai',
        m.personalia['nip'],
        key: 'nip',
      ),
      AdminField(
        Icons.location_on_outlined,
        'Tempat Lahir',
        m.personalia['pob'],
        key: 'pob',
      ),
      AdminField(
        Icons.calendar_today_outlined,
        'Tgl Lahir',
        m.personalia['dob'],
        key: 'dob',
      ),
      AdminField(
        Icons.chat_outlined,
        'WhatsApp',
        m.personalia['whatsapp'],
        key: 'whatsapp',
      ),
      AdminField(
        Icons.home_outlined,
        'Alamat',
        m.personalia['address'],
        key: 'address',
      ),
      AdminField(
        Icons.apartment,
        'Status Domisili',
        m.personalia['residency'],
        key: 'residency',
      ),
      AdminField(
        Icons.psychology_outlined,
        'Keahlian',
        m.personalia['expertise'],
        key: 'expertise',
      ),
      AdminField(
        Icons.school_outlined,
        'Pendidikan',
        m.personalia['education'],
        key: 'education',
      ),
      AdminField(
        Icons.verified_user_outlined,
        'Sertifikasi / Sanad',
        m.personalia['certification'],
        key: 'certification',
      ),
      AdminField(
        Icons.work_outline,
        'Kepegawaian',
        m.personalia['employment_status'],
        key: 'employment_status',
      ),
      AdminField(
        Icons.workspace_premium_outlined,
        'Jabatan',
        m.personalia['position'],
        key: 'position',
      ),
      AdminField(
        Icons.groups_outlined,
        'Kuota Binaan',
        m.personalia['quota'],
        key: 'quota',
      ),
    ];

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditMentorScreen(
          name: m.name,
          accentColor: accentColor,
          isDark: isDark,
          fields: fields.where((f) => f.key.isNotEmpty).toList(),
          onSave: (updated) {
            context.read<AdminCubit>().updateUserPersonalia(m.id, updated);
          },
        ),
      ),
    );
  }

  List<Widget> _buildSettingsSlivers(
    BuildContext context,
    AdminLoaded state,
    bool isDark,
    Color accentColor,
    bool isDesktop,
  ) {
    return [
      SliverPadding(
        padding: const EdgeInsets.all(24),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pengaturan Sistem',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Konfigurasi parameter operasional SmartSantren.',
                style: GoogleFonts.plusJakartaSans(
                  color: isDark ? Colors.white60 : Colors.black54,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 32),

              // Kategori: Profil Pondok

              _buildSettingsCategory(
                title: 'Profil Pondok',
                icon: Icons.account_balance_rounded,
                accentColor: accentColor,
                isDark: isDark,
                children: [
                  ValueListenableBuilder<String>(
                    valueListenable: pondokName,
                    builder: (context, name, _) {
                      return _buildSettingsTile(
                        label: 'Nama Pondok',
                        subLabel: name,
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: isDark ? Colors.white38 : Colors.black38,
                        ),
                        onTap: () async {
                          final result = await _showEditDialog(
                            context,
                            'Nama Pondok',
                            name,
                          );

                          if (result != null) {
                            pondokName.value = result;
                          }
                        },
                        isDark: isDark,
                      );
                    },
                  ),
                  _buildSettingsTile(
                    label: 'Alamat',
                    subLabel: 'Lokasi dan peta pondok',
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: isDark ? Colors.white38 : Colors.black38,
                    ),
                    onTap: () {},
                    isDark: isDark,
                  ),
                  _buildSettingsTile(
                    label: 'Website & Kontak',
                    subLabel: 'Informasi kontak publik',
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: isDark ? Colors.white38 : Colors.black38,
                    ),
                    onTap: () {},
                    isDark: isDark,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Kategori: Akses & Sistem

              _buildSettingsCategory(
                title: 'Akses & Sistem',
                icon: Icons.security_rounded,
                accentColor: accentColor,
                isDark: isDark,
                children: [
                  _buildSettingsTile(
                    label: 'Hierarki & Akses Peran',
                    subLabel: 'Konfigurasi tingkatan & izin role',
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: isDark ? Colors.white38 : Colors.black38,
                    ),
                    onTap: () => onMenuSelected('Hierarki & Akses'),
                    isDark: isDark,
                  ),
                  _buildSettingsTile(
                    label: 'Log Aktivitas',
                    subLabel: 'Audit jejak sistem & keamanan',
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: isDark ? Colors.white38 : Colors.black38,
                    ),
                    onTap: () {},
                    isDark: isDark,
                  ),
                  BlocBuilder<AccessCubit, AccessState>(
                    builder: (context, accessState) {
                      final mode = accessState.maintenanceMode;

                      return _buildSettingsTile(
                        label: 'Mode Perawatan',
                        subLabel: mode
                            ? 'Sistem dalam perawatan'
                            : 'Sistem berjalan normal',
                        trailing: Switch(
                          value: mode,
                          activeColor: Colors.amber,
                          onChanged: (v) {
                            showDialog(
                              context: context,
                              barrierColor: Colors.black.withValues(alpha: 0.8),
                              builder: (_) => MaintenanceModeDialog(
                                isActivating: v,
                                onConfirm: () {
                                  context
                                      .read<AccessCubit>()
                                      .togglePermission('maintenanceMode', v);
                                },
                              ),
                            );
                          },
                        ),
                        isDark: isDark,
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Kategori: Aplikasi

              _buildSettingsCategory(
                title: 'Aplikasi & Tampilan',
                icon: Icons.palette_rounded,
                accentColor: Colors.purple,
                isDark: isDark,
                children: [
                  _buildSettingsTile(
                    label: 'Mode Gelap',
                    trailing: Switch(
                      value: isDark,
                      onChanged: (v) => context.read<ThemeCubit>().setTheme(
                            v ? ThemeMode.dark : ThemeMode.light,
                          ),
                    ),
                    isDark: isDark,
                  ),
                  _buildSettingsTile(
                    label: 'Warna Aksen',
                    subLabel: 'Pilih warna tema utama',
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: accentColor,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isDark ? Colors.white24 : Colors.black12,
                              width: 2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: isDark ? Colors.white38 : Colors.black38,
                        ),
                      ],
                    ),
                    onTap: () {},
                    isDark: isDark,
                  ),
                ],
              ),

              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    ];
  }

  Widget _buildSettingsCategory({
    required String title,
    required IconData icon,
    required List<Widget> children,
    required Color accentColor,
    required bool isDark,
  }) {
    return SolariumCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: accentColor, size: 20),
                ),
                const SizedBox(width: 14),
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required String label,
    String? subLabel,
    required Widget trailing,
    VoidCallback? onTap,
    required bool isDark,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  if (subLabel != null)
                    Text(
                      subLabel,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: isDark ? Colors.white54 : Colors.black54,
                      ),
                    ),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }

  List<Widget> _buildHierarkiAksesSlivers(
    BuildContext context,
    bool isDark,
    Color accentColor,
    bool isDesktop,
  ) {
    return [
      SliverPadding(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 32 : 16,
          vertical: 24,
        ),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => onMenuSelected('Pengaturan'),
                    icon: Icon(
                      Icons.arrow_back_rounded,
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Hierarki & Akses Peran',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w900,
                      fontSize: 26,
                      letterSpacing: -0.5,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 6),

              Text(
                'Konfigurasi tingkatan hierarki dan izin operasional sistem.',
                style: GoogleFonts.plusJakartaSans(
                  color: isDark ? Colors.white54 : Colors.black45,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 32),

              SolariumCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.account_tree_rounded, color: accentColor),
                        const SizedBox(width: 12),
                        Text(
                          'Tingkatan Hierarki',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildRoleItemHierarki(
                      'Super Admin',
                      'Akses penuh ke seluruh sistem & audit log',
                      Icons.verified_user,
                      Colors.purple,
                      true,
                      isDark,
                    ),
                    _buildRoleItemHierarki(
                      'Administrator',
                      'Manajemen operasional harian & data master',
                      Icons.admin_panel_settings,
                      accentColor,
                      false,
                      isDark,
                    ),
                    _buildRoleItemHierarki(
                      'Mentor (Ustadz)',
                      'Manajemen akademik & bimbingan santri',
                      Icons.school_rounded,
                      Colors.green,
                      false,
                      isDark,
                    ),
                    _buildRoleItemHierarki(
                      'Santri',
                      'Akses personal, setoran, dan riwayat ibadah',
                      Icons.person,
                      Colors.orange,
                      false,
                      isDark,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Permission Configuration Section

              BlocBuilder<AccessCubit, AccessState>(
                builder: (context, access) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Izin Akses Mentor',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (isDesktop) ...[
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 3,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 2.5,
                          children: [
                            _buildPermissionCardHierarki(
                              'Edit Data Santri',
                              Icons.edit_document,
                              accentColor,
                              access.mentorCanEditSantri,
                              isDark,
                              (v) => context
                                  .read<AccessCubit>()
                                  .togglePermission('mentorCanEditSantri', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Hapus Data Santri',
                              Icons.delete_sweep_rounded,
                              Colors.redAccent,
                              access.mentorCanDeleteSantri,
                              isDark,
                              (v) => context
                                  .read<AccessCubit>()
                                  .togglePermission('mentorCanDeleteSantri', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Input Setoran',
                              Icons.menu_book_rounded,
                              Colors.green,
                              access.mentorCanInputSetoran,
                              isDark,
                              (v) => context
                                  .read<AccessCubit>()
                                  .togglePermission('mentorCanInputSetoran', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Transfer Santri',
                              Icons.sync_alt_rounded,
                              Colors.orange,
                              access.mentorCanTransferSantri,
                              isDark,
                              (v) => context
                                  .read<AccessCubit>()
                                  .togglePermission(
                                      'mentorCanTransferSantri', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Lihat Keuangan',
                              Icons.account_balance_wallet_rounded,
                              Colors.teal,
                              access.mentorCanViewFinancials,
                              isDark,
                              (v) => context
                                  .read<AccessCubit>()
                                  .togglePermission(
                                      'mentorCanViewFinancials', v),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        Text(
                          'Izin Akses Administrator',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 16),
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 3,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 2.5,
                          children: [
                            _buildPermissionCardHierarki(
                              'Eksport Data',
                              Icons.ios_share_rounded,
                              Colors.purple,
                              access.adminCanExportData,
                              isDark,
                              (v) => context
                                  .read<AccessCubit>()
                                  .togglePermission('adminCanExportData', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Reset Password',
                              Icons.lock_reset_rounded,
                              Colors.deepOrange,
                              access.adminCanResetPasswords,
                              isDark,
                              (v) => context
                                  .read<AccessCubit>()
                                  .togglePermission(
                                      'adminCanResetPasswords', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Kelola Pengumuman',
                              Icons.campaign_rounded,
                              Colors.pinkAccent,
                              access.adminCanManageAnnouncements,
                              isDark,
                              (v) => context
                                  .read<AccessCubit>()
                                  .togglePermission(
                                      'adminCanManageAnnouncements', v),
                            ),
                          ],
                        ),
                      ] else ...[
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.6,
                          children: [
                            _buildPermissionCardHierarki(
                              'Edit Data Santri',
                              Icons.edit_document,
                              accentColor,
                              access.mentorCanEditSantri,
                              isDark,
                              (v) => context
                                  .read<AccessCubit>()
                                  .togglePermission('mentorCanEditSantri', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Hapus Data Santri',
                              Icons.delete_sweep_rounded,
                              Colors.redAccent,
                              access.mentorCanDeleteSantri,
                              isDark,
                              (v) => context
                                  .read<AccessCubit>()
                                  .togglePermission('mentorCanDeleteSantri', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Input Setoran',
                              Icons.menu_book_rounded,
                              Colors.green,
                              access.mentorCanInputSetoran,
                              isDark,
                              (v) => context
                                  .read<AccessCubit>()
                                  .togglePermission('mentorCanInputSetoran', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Transfer Santri',
                              Icons.sync_alt_rounded,
                              Colors.orange,
                              access.mentorCanTransferSantri,
                              isDark,
                              (v) => context
                                  .read<AccessCubit>()
                                  .togglePermission(
                                      'mentorCanTransferSantri', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Lihat Keuangan',
                              Icons.account_balance_wallet_rounded,
                              Colors.teal,
                              access.mentorCanViewFinancials,
                              isDark,
                              (v) => context
                                  .read<AccessCubit>()
                                  .togglePermission(
                                      'mentorCanViewFinancials', v),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        Text(
                          'Izin Akses Administrator',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 16),
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.6,
                          children: [
                            _buildPermissionCardHierarki(
                              'Eksport Data',
                              Icons.ios_share_rounded,
                              Colors.purple,
                              access.adminCanExportData,
                              isDark,
                              (v) => context
                                  .read<AccessCubit>()
                                  .togglePermission('adminCanExportData', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Reset Password',
                              Icons.lock_reset_rounded,
                              Colors.deepOrange,
                              access.adminCanResetPasswords,
                              isDark,
                              (v) => context
                                  .read<AccessCubit>()
                                  .togglePermission(
                                      'adminCanResetPasswords', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Kelola Pengumuman',
                              Icons.campaign_rounded,
                              Colors.pinkAccent,
                              access.adminCanManageAnnouncements,
                              isDark,
                              (v) => context
                                  .read<AccessCubit>()
                                  .togglePermission(
                                      'adminCanManageAnnouncements', v),
                            ),
                          ],
                        ),
                      ],
                    ],
                  );
                },
              ),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    ];
  }

  Widget _buildRoleItemHierarki(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    bool isTop,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: isDark ? Colors.white38 : Colors.black45,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (!isTop)
            Icon(
              Icons.lock_open_rounded,
              color: Colors.green.withValues(alpha: 0.5),
              size: 16,
            ),
        ],
      ),
    );
  }

  Widget _buildPermissionCardHierarki(
    String title,
    IconData icon,
    Color color,
    bool isEnabled,
    bool isDark,
    Function(bool) onChanged,
  ) {
    return SolariumCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Switch.adaptive(
                value: isEnabled,
                onChanged: onChanged,
                activeColor: color,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<String?> _showEditDialog(
    BuildContext context,
    String title,
    String initialValue,
  ) async {
    final controller = TextEditingController(text: initialValue);

    final isDark = Theme.of(context).brightness == Brightness.dark;

    final accentColor = isDark ? Colors.greenAccent : const Color(0xFF1B5E20);

    return showDialog<String>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: SolariumCard(
            padding: const EdgeInsets.all(24),
            enableBlur: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Edit $title',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: controller,
                  autofocus: true,
                  style: GoogleFonts.plusJakartaSans(
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  decoration: InputDecoration(
                    labelText: title,
                    labelStyle: GoogleFonts.plusJakartaSans(
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                    filled: true,
                    fillColor: isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.black.withValues(alpha: 0.03),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: isDark ? Colors.white12 : Colors.black12,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: accentColor, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(
                        'Batal',
                        style: GoogleFonts.plusJakartaSans(
                          color: isDark ? Colors.white60 : Colors.black54,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, controller.text),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Simpan',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Simple data holder for a single personalia field

// REDUNDANT CLASSES REMOVED (Relocated to admin_common_widgets.dart)

/// Tab item model for the underline tab bar.

class _TabItem {
  final String value;

  final String label;

  const _TabItem(this.value, this.label);
}
