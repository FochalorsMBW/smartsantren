import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import 'package:smartsantren/core/utils/pdf_generator.dart';
import 'package:smartsantren/core/widgets/solarium_background.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';
import 'package:smartsantren/core/theme/theme_cubit.dart';
import '../../../../core/widgets/solarium_theme_reveal.dart';
import '../../../auth/data/models/user_model.dart';
import '../cubit/admin_cubit.dart';
import 'santri_management_screen.dart';
import 'registered_santri_management_screen.dart';
import '../widgets/add_user_form.dart';
import '../widgets/admin_common_widgets.dart';
import '../widgets/mentor_list_item.dart';
import 'edit_mentor_screen.dart';
import '../../../../core/widgets/logout_confirmation_dialog.dart';
import '../../../profile/presentation/pages/profile_settings_page.dart';
import '../../../notifications/presentation/widgets/notification_button.dart';
import 'package:smartsantren/core/widgets/gooey_bottom_nav.dart';
import 'package:smartsantren/core/access/access_cubit.dart';
import '../../../../core/widgets/maintenance_mode_dialog.dart';

/// Admin Dashboard UI — Solarium Design System
class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  String _activeMenu = 'Overview'; // Tracks the currently active sub-menu
  @override
  void initState() {
    super.initState();
  }

  final ValueNotifier<String> pondokName = ValueNotifier<String>(
    'Pondok Pesantren SmartSantren',
  );

  @override
  void dispose() {
    pondokName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AdminDashboardView(
      activeMenu: _activeMenu,
      onMenuSelected: (menu) {
        setState(() {
          _activeMenu = menu;
        });
      },
      pondokName: pondokName,
    );
  }
}

class _AdminDashboardView extends StatelessWidget {
  final String activeMenu;
  final ValueChanged<String> onMenuSelected;
  final ValueNotifier<String> pondokName;

  _AdminDashboardView({
    required this.activeMenu,
    required this.onMenuSelected,
    required this.pondokName,
  });

  void _showAddUserForm(
    BuildContext context, {
    UserRole initialRole = UserRole.santri,
  }) {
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

  Widget _buildSidebar(
    BuildContext context,
    bool isDark,
    Color accentColor,
    Function(String) onTap,
  ) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // App Logo section
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 50, 24, 32),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B5E20),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.school, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                'SmartSantren',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),

        _buildDrawerItem(
          isDark: isDark,
          icon: Icons.grid_view_rounded,
          title: 'Overview',
          isActive: activeMenu == 'Overview',
          onTap: () => onTap('Overview'),
          accentColor: accentColor,
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
          child: Text(
            'MANAJEMEN DASHBOARD',
            style: TextStyle(
              color: isDark ? Colors.white38 : Colors.black38,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
        ),

        // ── SANTRI SECTION ──
        _buildExpansionMenu(
          isDark: isDark,
          icon: Icons.people_outline_rounded,
          title: 'Manajemen Santri',
          subMenus: ['Direktori Santri', 'Rekapitulasi Ibadah'],
          activeMenu: activeMenu,
          onMenuSelected: onTap,
          accentColor: accentColor,
        ),

        // ── MENTOR SECTION ──
        _buildExpansionMenu(
          isDark: isDark,
          icon: Icons.supervisor_account_outlined,
          title: 'Manajemen Mentor',
          subMenus: ['Direktori Mentor', 'Santri Binaan', 'Performa'],
          activeMenu: activeMenu,
          onMenuSelected: onTap,
          accentColor: accentColor,
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Divider(
            height: 1,
            color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
          ),
        ),

        _buildExpansionMenu(
          isDark: isDark,
          icon: Icons.settings_outlined,
          title: 'Opsi Sistem',
          subMenus: ['Pengaturan', 'Hierarki & Akses'],
          activeMenu: activeMenu,
          onMenuSelected: onTap,
          accentColor: accentColor,
        ),
        const SizedBox(height: 4),
        _buildDrawerItem(
          isDark: isDark,
          icon: Icons.logout_rounded,
          title: 'Keluar',
          isActive: false,
          onTap: () {
            showDialog(
              context: context,
              builder:
                  (ctx) => LogoutConfirmationDialog(
                    onConfirm: () => context.read<AuthCubit>().logout(),
                  ),
            );
          },
          accentColor: Colors.redAccent,
        ),
      ],
    );
  }

  Widget _buildBottomNav(
    bool isDark,
    Color deepGreen,
    Color accentColor,
    Function(String) onTap,
  ) {
    return GooeyBottomNav(
      currentIndex: _getCurrentIndex(activeMenu),
      onIndexChanged: (index) {
        // Direct tap on item (will only trigger if no subMenu)
        final menus = ['Overview', 'Direktori Santri', 'Direktori Mentor', 'Pengaturan'];
        onTap(menus[index]);
      },
      onSubMenuSelected: (index, subLabel) {
        onTap(subLabel);
      },
      accentColor: accentColor,
      isDark: isDark,
      items: [
        GooeyNavItem(
          icon: Icons.grid_view_rounded,
          selectedIcon: Icons.grid_view_rounded,
          label: 'Beranda',
        ),
        GooeyNavItem(
          icon: Icons.people_rounded,
          selectedIcon: Icons.people_rounded,
          label: 'Santri',
          subMenu: const [
            GooeySubMenuItem(
              icon: Icons.person_add_alt_1_rounded,
              label: 'Direktori Santri',
            ),
            GooeySubMenuItem(
              icon: Icons.analytics_rounded,
              label: 'Rekapitulasi Ibadah',
            ),
          ],
        ),
        GooeyNavItem(
          icon: Icons.supervisor_account_rounded,
          selectedIcon: Icons.supervisor_account_rounded,
          label: 'Mentor',
          subMenu: const [
            GooeySubMenuItem(
              icon: Icons.assignment_ind_rounded,
              label: 'Direktori Mentor',
            ),
            GooeySubMenuItem(
              icon: Icons.people_outline_rounded,
              label: 'Santri Binaan',
            ),
            GooeySubMenuItem(
              icon: Icons.auto_awesome_rounded,
              label: 'Performa',
            ),
          ],
        ),
        GooeyNavItem(
          icon: Icons.settings_rounded,
          selectedIcon: Icons.settings_rounded,
          label: 'Opsi',
        ),
      ],
    );
  }

  int _getCurrentIndex(String menu) {
    if (menu == 'Overview') return 0;
    if (menu == 'Direktori Santri' ||
        menu == 'Daftar & Registrasi' ||
        menu == 'Rekapitulasi Ibadah')
      return 1;
    if (menu == 'Direktori Mentor' ||
        menu == 'Santri Binaan' ||
        menu == 'Performa')
      return 2;
    if (menu == 'Pengaturan' || menu == 'Hierarki & Akses') return 3;
    return 0;
  }

  Widget _buildBottomNavItem(IconData icon, String label, bool isActive, VoidCallback onTap, Color accentColor) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? accentColor.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isActive ? accentColor : Colors.grey, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
                color: isActive ? accentColor : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildActiveSlivers(
    BuildContext context,
    AdminLoaded state,
    bool isDark,
    Color accentColor,
    bool isDesktop,
  ) {
    switch (activeMenu) {
      case 'Overview':
        return _buildOverviewSlivers(
          context,
          state,
          isDark,
          accentColor,
          isDesktop,
        );
      case 'Direktori Santri':
      case 'Daftar & Registrasi':
        return _buildDaftarRegistrasiSlivers(
          context,
          state,
          isDark,
          accentColor,
          isDesktop,
        );
      case 'Rekapitulasi Ibadah':
        return _buildRekapitulasiSlivers(
          context,
          state,
          isDark,
          accentColor,
          isDesktop,
        );
      case 'Direktori Mentor':
        return _buildDirektoriMentorSlivers(
          context,
          state,
          isDark,
          accentColor,
          isDesktop,
        );
      case 'Santri Binaan':
        return _buildSantriBinaanSlivers(
          context,
          state,
          isDark,
          accentColor,
          isDesktop,
        );
      case 'Performa':
        return _buildPerformaMentorSlivers(
          context,
          state,
          isDark,
          accentColor,
          isDesktop,
        );
      case 'Pengaturan':
        return _buildSettingsSlivers(
          context,
          state,
          isDark,
          accentColor,
          isDesktop,
        );
      case 'Hierarki & Akses':
        return _buildHierarkiAksesSlivers(
          context,
          isDark,
          accentColor,
          isDesktop,
        );
      default:
        return _buildOverviewSlivers(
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
              isDesktop ? 32 : 16,
              24,
              isDesktop ? 32 : 16,
              0,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.amber,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mode Perawatan Aktif',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Colors.amber,
                        ),
                      ),
                      Text(
                        'Akses Santri & Mentor saat ini dibatasi untuk pemeliharaan.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.amber.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      SliverPadding(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 32 : 16,
          vertical: 24,
        ),
        sliver: SliverToBoxAdapter(
          child:
              isDesktop
                  ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: _buildStatCard(
                          'Total Santri',
                          state.totalSantriCount.toString(),
                          Icons.people_alt_outlined,
                          Colors.blue,
                          isDark,
                          height: 240,
                          onTap: () => onMenuSelected('Daftar & Registrasi'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 3,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _buildStatCard(
                                    'Total Mentor',
                                    state.totalMentorCount.toString(),
                                    Icons.supervisor_account_outlined,
                                    accentColor,
                                    isDark,
                                    height: 112,
                                    onTap:
                                        () => onMenuSelected('Direktori Mentor'),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildStatCard(
                                    'Total Pengguna',
                                    totalPengguna.toString(),
                                    Icons.groups_outlined,
                                    Colors.purple,
                                    isDark,
                                    height: 112,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildStatCard(
                                    'Admin',
                                    state.totalAdminCount.toString(),
                                    Icons.admin_panel_settings_outlined,
                                    Colors.orange,
                                    isDark,
                                    height: 112,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: BlocBuilder<AccessCubit, AccessState>(
                                    builder: (context, accessState) {
                                      final maintenance =
                                          accessState.maintenanceMode;
                                      return _buildStatCard(
                                        'Sistem',
                                        maintenance ? 'Maintenance' : 'Aktif',
                                        maintenance
                                            ? Icons.construction_rounded
                                            : Icons.verified_outlined,
                                        maintenance
                                            ? Colors.amber
                                            : Colors.green,
                                        isDark,
                                        height: 112,
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                  : Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              'Santri',
                              state.totalSantriCount.toString(),
                              Icons.people_alt_outlined,
                              Colors.blue,
                              isDark,
                              height: 140,
                              onTap:
                                  () => onMenuSelected('Daftar & Registrasi'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              'Mentor',
                              state.totalMentorCount.toString(),
                              Icons.supervisor_account_outlined,
                              accentColor,
                              isDark,
                              height: 140,
                              onTap: () => onMenuSelected('Direktori Mentor'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              'Admin',
                              state.totalAdminCount.toString(),
                              Icons.admin_panel_settings_outlined,
                              Colors.orange,
                              isDark,
                              height: 140,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              'Total Pengguna',
                              totalPengguna.toString(),
                              Icons.groups_outlined,
                              Colors.purple,
                              isDark,
                              height: 140,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      BlocBuilder<AccessCubit, AccessState>(
                        builder: (context, accessState) {
                          final maintenance = accessState.maintenanceMode;
                          return _buildStatCard(
                            'Status Sistem',
                            maintenance ? 'Maintenance' : 'Aktif',
                            maintenance
                                ? Icons.construction_rounded
                                : Icons.verified_outlined,
                            maintenance ? Colors.amber : Colors.green,
                            isDark,
                            height: 100,
                          );
                        },
                      ),
                    ],
                  ),
        ),
      ),
      SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: isDesktop ? 32 : 16),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quick Action Board',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final itemWidth = (constraints.maxWidth - 32) / 3;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildQuickActionItem(
                        context,
                        'Pendaftaran',
                        Icons.person_add_alt_1_rounded,
                        accentColor,
                        () => _showAddUserForm(context),
                        width: itemWidth,
                      ),
                      _buildQuickActionItem(
                        context,
                        'Export Data',
                        Icons.ios_share_rounded,
                        Colors.blue,
                        () => PdfGenerator.generateAdminReport(
                          state.santris,
                          context,
                        ),
                        width: itemWidth,
                      ),
                      _buildQuickActionItem(
                        context,
                        'Pengaturan',
                        Icons.tune_rounded,
                        Colors.orange,
                        () => onMenuSelected('Pengaturan'),
                        width: itemWidth,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Text(
                    'Queue Pendaftaran',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => onMenuSelected('Daftar & Registrasi'),
                    child: Text(
                      'Lihat Semua',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: accentColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SolariumCard(
                margin: EdgeInsets.zero,
                padding: const EdgeInsets.all(20),
                enableBlur: true,
                child: Column(
                  children: [
                    _buildQueueItem(
                      'Fulan bin Fulan',
                      'Calon Santri',
                      '2 jam yang lalu',
                      accentColor,
                      isDark,
                    ),
                    const Divider(height: 24, thickness: 0.5),
                    _buildQueueItem(
                      'Abdullah',
                      'Calon Santri',
                      '5 jam yang lalu',
                      accentColor,
                      isDark,
                    ),
                    const Divider(height: 24, thickness: 0.5),
                    _buildQueueItem(
                      'Fatimah',
                      'Calon Mentor',
                      'Kemarin',
                      Colors.orange,
                      isDark,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48), // Bottom spacing
            ],
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildDaftarRegistrasiSlivers(
    BuildContext context,
    AdminLoaded state,
    bool isDark,
    Color accentColor,
    bool isDesktop,
  ) {
    return [
      const SliverFillRemaining(
        hasScrollBody: true,
        child: RegisteredSantriManagementScreen(),
      ),
    ];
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
              Row(
                children: [
                  IconButton(
                    onPressed: () => onMenuSelected('Daftar & Registrasi'),
                    icon: Icon(
                      Icons.arrow_back_rounded,
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Analitik Eksekutif',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildSummaryMetric(
                          'Efisiensi Hafalan',
                          '84%',
                          Colors.blue,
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
                            enabled: true,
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
                                        color:
                                            isDark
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
                                        color:
                                            isDark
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
                            getDrawingHorizontalLine:
                                (value) => FlLine(
                                  color:
                                      isDark
                                          ? Colors.white10
                                          : Colors.grey.shade200,
                                  strokeWidth: 1,
                                ),
                          ),
                          barGroups: [
                            _buildBarGroup(0, 85, 96, 70, isDark),
                            _buildBarGroup(1, 78, 90, 65, isDark),
                            _buildBarGroup(2, 90, 98, 80, isDark),
                            _buildBarGroup(3, 82, 94, 72, isDark),
                            _buildBarGroup(4, 88, 100, 85, isDark),
                            _buildBarGroup(5, 75, 88, 60, isDark),
                            _buildBarGroup(6, 92, 95, 90, isDark),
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
  ) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: hafalan,
          color: Colors.blue,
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
    final deepGreen = const Color(0xFF1B5E20);
    final accentColor = isDark ? Colors.greenAccent : deepGreen;
    final isDesktop = MediaQuery.of(context).size.width > 800;

    void handleMenuSelect(String menu) {
      onMenuSelected(menu);
      final scaffold = Scaffold.maybeOf(context);
      if (!isDesktop && (scaffold?.isDrawerOpen ?? false)) {
        Navigator.of(context).pop(); // close drawer
      }
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      extendBody: true,
      bottomNavigationBar: AnimatedSize(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutQuart,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          reverseDuration: const Duration(milliseconds: 300),
          transitionBuilder: (child, anim) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: anim, curve: Curves.easeInOutQuart)),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.9, end: 1.0).animate(anim),
              child: FadeTransition(opacity: anim, child: child),
            ),
          ),
          child: isDesktop 
              ? const SizedBox.shrink(key: ValueKey('bottom_none'))
              : KeyedSubtree(
                  key: const ValueKey('bottom_nav'),
                  child: _buildBottomNav(isDark, deepGreen, accentColor, handleMenuSelect),
                ),
        ),
      ),
      body: SolariumBackground(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Sidebar Nav: Smooth Width Animation ──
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

            // ── Main Content Area ──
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
                      child: CustomScrollView(
                        key: ValueKey(activeMenu),
                      slivers: [
                        // ── Solarium SliverAppBar ────────────────────────
                        SliverAppBar(
                          pinned: true,
                          expandedHeight: 200,
                          backgroundColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          automaticallyImplyLeading: false,
                          leading: null,
                          actions: [
                            const NotificationButton(),
                            Builder(
                              builder: (btnCtx) {
                                return IconButton(
                                  icon: Icon(
                                    isDark ? Icons.light_mode : Icons.dark_mode,
                                    color: Colors.white,
                                  ),
                                  onPressed: () async {
                                    // Trigger reveal from top-right corner as requested
                                    final revealState = SolariumThemeReveal.of(
                                      btnCtx,
                                    );
                                    if (revealState != null) {
                                      final size = MediaQuery.of(btnCtx).size;
                                      await revealState.reveal(
                                        from: Offset(size.width, 0),
                                      );
                                    }

                                    if (btnCtx.mounted) {
                                      btnCtx.read<ThemeCubit>().setTheme(
                                        isDark
                                            ? ThemeMode.light
                                            : ThemeMode.dark,
                                      );
                                    }
                                  },
                                );
                              },
                            ),
                            isDesktop
                                ? TextButton.icon(
                                  icon: const Icon(
                                    Icons.picture_as_pdf,
                                    color: Colors.white,
                                  ),
                                  label: Text(
                                    'Export',
                                    style: GoogleFonts.plusJakartaSans(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  onPressed:
                                      () => PdfGenerator.generateAdminReport(
                                        state.santris,
                                        context,
                                      ),
                                )
                                : IconButton(
                                  icon: const Icon(
                                    Icons.picture_as_pdf,
                                    color: Colors.white,
                                  ),
                                  onPressed:
                                      () => PdfGenerator.generateAdminReport(
                                        state.santris,
                                        context,
                                      ),
                                ),
                            if (isDesktop) const SizedBox(width: 16),
                            PopupMenuButton<String>(
                              offset: const Offset(0, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              onSelected: (value) {
                                if (value == 'logout') {
                                  showDialog(
                                    context: context,
                                    barrierColor: Colors.black.withValues(
                                      alpha: 0.8,
                                    ),
                                    builder:
                                        (dCtx) => LogoutConfirmationDialog(
                                          onConfirm:
                                              () =>
                                                  context
                                                      .read<AuthCubit>()
                                                      .logout(),
                                        ),
                                  );
                                }
                                if (value == 'profile' || value == 'settings') {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) => const ProfileSettingsPage(),
                                    ),
                                  );
                                }
                              },
                              itemBuilder:
                                  (ctx) => [
                                    PopupMenuItem(
                                      value: 'profile',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.person_outline,
                                            size: 20,
                                            color: accentColor,
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            'Profil Saya',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'settings',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.settings_outlined,
                                            size: 20,
                                            color: accentColor,
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            'Pengaturan',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 14,
                                            ),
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
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 14,
                                              color: Colors.redAccent,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white24,
                                    width: 2,
                                  ),
                                ),
                                child: CircleAvatar(
                                  radius: 16,
                                  backgroundImage: ResizeImage(
                                    const NetworkImage(
                                      'https://ui-avatars.com/api/?name=Admin+Pusat&background=1B5E20&color=fff',
                                    ),
                                    width: 96,
                                    height: 96,
                                  ),
                                  backgroundColor: deepGreen,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                          ],
                          flexibleSpace: FlexibleSpaceBar(
                            collapseMode: CollapseMode.pin,
                            background: Stack(
                              children: [
                                // ── Premium Mesh Gradient Background ──
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        deepGreen,
                                        const Color(0xFF2E7D32),
                                      ],
                                    ),
                                  ),
                                ),
                                // Animated/Static Mesh Blobs
                                Positioned(
                                  top: -50,
                                  right: -20,
                                  child: Container(
                                    width: 200,
                                    height: 200,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.greenAccent.withValues(
                                        alpha: 0.15,
                                      ),
                                    ),
                                    child: BackdropFilter(
                                      filter: ImageFilter.blur(
                                        sigmaX: 40,
                                        sigmaY: 40,
                                      ),
                                      child: Container(
                                        color: Colors.transparent,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 20,
                                  left: -30,
                                  child: Container(
                                    width: 150,
                                    height: 150,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.lightGreen.withValues(
                                        alpha: 0.1,
                                      ),
                                    ),
                                    child: BackdropFilter(
                                      filter: ImageFilter.blur(
                                        sigmaX: 30,
                                        sigmaY: 30,
                                      ),
                                      child: Container(
                                        color: Colors.transparent,
                                      ),
                                    ),
                                  ),
                                ),
                                // ── Header Content ──
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final double expandedHeight = 200.0;
                                    final double collapsedHeight =
                                        kToolbarHeight +
                                        MediaQuery.of(context).padding.top;
                                    final double currentHeight =
                                        constraints.maxHeight;
                                    final double opacity = ((currentHeight -
                                                collapsedHeight) /
                                            (expandedHeight - collapsedHeight))
                                        .clamp(0.0, 1.0);

                                    return Opacity(
                                      opacity:
                                          opacity < 0.2
                                              ? 0.0
                                              : (opacity - 0.2) / 0.8,
                                      child: SafeArea(
                                        child: Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            24,
                                            16,
                                            24,
                                            16,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
                                            children: [
                                              Row(
                                                children: [
                                                  Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        'Assalamu\'alaikum,',
                                                        style:
                                                            GoogleFonts.plusJakartaSans(
                                                              color:
                                                                  Colors
                                                                      .white70,
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                      ),
                                                      Text(
                                                        'Admin Pusat',
                                                        style:
                                                            GoogleFonts.plusJakartaSans(
                                                              color:
                                                                  Colors.white,
                                                              fontSize: 22,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w800,
                                                              letterSpacing:
                                                                  -0.5,
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                  const Spacer(),
                                                  // Optional glowing indicator
                                                  Container(
                                                    width: 8,
                                                    height: 8,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: Colors.greenAccent,
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color: Colors
                                                              .greenAccent
                                                              .withValues(
                                                                alpha: 0.5,
                                                              ),
                                                          blurRadius: 8,
                                                          spreadRadius: 2,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 16),
                                              // ── Executive Summary Message ──
                                              InkWell(
                                                onTap:
                                                    () => onMenuSelected(
                                                      'Daftar & Registrasi',
                                                    ),
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 16,
                                                        vertical: 12,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white
                                                        .withValues(alpha: 0.1),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          16,
                                                        ),
                                                    border: Border.all(
                                                      color: Colors.white
                                                          .withValues(
                                                            alpha: 0.1,
                                                          ),
                                                    ),
                                                  ),
                                                  child: Row(
                                                    children: [
                                                      Icon(
                                                        Icons.campaign_outlined,
                                                        color:
                                                            Colors.greenAccent,
                                                        size: 20,
                                                      ),
                                                      const SizedBox(width: 12),
                                                      Expanded(
                                                        child: Text(
                                                          'Sistem berjalan normal. Ada 5 santri baru yang memerlukan penugasan mentor hari ini.',
                                                          style:
                                                              GoogleFonts.plusJakartaSans(
                                                                color:
                                                                    Colors
                                                                        .white,
                                                                fontSize: 13,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                              ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),

                        // ── Content ──────────────────────────────────────
                        ..._buildActiveSlivers(
                          context,
                          state,
                          isDark,
                          accentColor,
                          isDesktop,
                        ),
                        ],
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
      drawer: null,
      floatingActionButton:
          activeMenu == 'Direktori Mentor'
              ? FloatingActionButton(
                onPressed:
                    () =>
                        _showAddUserForm(context, initialRole: UserRole.mentor),
                backgroundColor: accentColor,
                shape: const CircleBorder(),
                elevation: 4,
                child: const Icon(Icons.add, color: Colors.white),
              )
              : null,
    );
  }

  Widget _buildStatCard(
    String title,
    String count,
    IconData icon,
    Color color,
    bool isDark, {
    double? height,
    VoidCallback? onTap,
  }) {
    return SolariumCard(
      onTap: onTap,
      constraints: height != null ? BoxConstraints(minHeight: height) : null,
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enableBlur: true,
      useRepaintBoundary: true,
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Top Section: Icon & Detail Indicator
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.1),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const Spacer(),
              Icon(
                Icons.north_east,
                size: 14,
                color: color.withValues(alpha: 0.5),
              ),
            ],
          ),
          const Spacer(flex: 2), // Flexible spacing that shrinks if needed
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              count,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 32,
                height: 1.0,
                color: isDark ? Colors.white : Colors.black87,
              ),
              maxLines: 1,
            ),
          ),
          const Spacer(flex: 1), // Minor flexible spacing
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              color: isDark ? Colors.white60 : Colors.black54,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(flex: 1), 
        ],
      ),
    );
  }

  Widget _buildQuickActionItem(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap, {
    required double width,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SolariumCard(
      width: width,
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      borderRadius: 16,
      enableBlur: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQueueItem(
    String name,
    String type,
    String time,
    Color color,
    bool isDark,
  ) {
    return InkWell(
      onTap: () {}, // For future detail view
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                type == 'Calon Mentor'
                    ? Icons.supervisor_account_rounded
                    : Icons.person_rounded,
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    type,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white38 : Colors.black45,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              time,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white30 : Colors.black38,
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
        // ── Search Bar ──
        Container(
          height: 48,
          decoration: BoxDecoration(
            color:
                isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.black.withValues(alpha: 0.02),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color:
                  isDark
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.black.withValues(alpha: 0.05),
            ),
          ),
          child: TextField(
            onChanged:
                (val) => context.read<AdminCubit>().searchUsersAndSantris(val),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              color: isDark ? Colors.white : Colors.black87,
            ),
            decoration: InputDecoration(
              hintText: 'Cari nama mentor...',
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
        Row(
          children: [
            // ── Gender Toggle ──
            Expanded(
              flex: 3,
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
                  context.read<AdminCubit>().setGenderFilter(
                    newSelection.first,
                  );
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
                    color:
                        isDark
                            ? Colors.white12
                            : Colors.black.withValues(alpha: 0.05),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // ── Sort Toggle ──
            InkWell(
              onTap: () => context.read<AdminCubit>().toggleSortOrder(),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: accentColor.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Icon(
                      state.sortAscending
                          ? Icons.sort_by_alpha_rounded
                          : Icons.sort_by_alpha_outlined,
                      size: 16,
                      color: accentColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      state.sortAscending ? 'A-Z' : 'Z-A',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: accentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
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
              // ── Filter & Search Row ──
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
      else
        SliverPadding(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 32 : 16,
            vertical: 8,
          ),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isDesktop ? 3 : 2,
              mainAxisExtent: 90, // Compact height for grid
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
                isCompact: true, // New property for grid mode
                onEdit:
                    () =>
                        _openEditMentorScreen(context, m, accentColor, isDark),
                onDelete: () => context.read<AdminCubit>().deleteUser(m.id),
              );
            }, childCount: mentors.length),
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

  // ── SANTRI BINAAN (REFACTORED FROM PLOTTING) ────────────────────────────────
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

  // ── PERFORMA MENTOR ─────────────────────────────────────────────────────────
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
                              Colors.blue,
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
                          color:
                              isDark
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
        color:
            isDark
                ? Colors.white.withValues(alpha: 0.03)
                : Colors.black.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              isDark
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
    final charcoal = const Color(0xFF1C1917);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color:
                isActive
                    ? (isDark
                        ? accentColor.withOpacity(0.12)
                        : const Color(0xFF1B5E20).withOpacity(0.08))
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color:
                    isActive
                        ? accentColor
                        : (isDark ? Colors.white60 : Colors.black45),
                size: 20,
              ),
              const SizedBox(width: 16),
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color:
                      isActive
                          ? (isDark ? Colors.white : charcoal)
                          : (isDark ? Colors.white60 : Colors.black87),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExpansionMenu({
    required bool isDark,
    required IconData icon,
    required String title,
    required List<String> subMenus,
    required String activeMenu,
    required Function(String) onMenuSelected,
    required Color accentColor,
  }) {
    final isAnyActive = subMenus.contains(activeMenu);
    final charcoal = const Color(0xFF1C1917);
    return ExpansionTile(
      leading: Icon(
        icon,
        color:
            isAnyActive
                ? accentColor
                : (isDark ? Colors.white70 : Colors.black54),
      ),
      title: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          fontWeight: isAnyActive ? FontWeight.w700 : FontWeight.w500,
          color:
              isAnyActive
                  ? (isDark ? Colors.white : charcoal)
                  : (isDark ? Colors.white70 : Colors.black87),
        ),
      ),
      iconColor: isDark ? Colors.white70 : Colors.black45,
      collapsedIconColor: isDark ? Colors.white70 : Colors.black45,
      shape: const Border(), // remove dividers
      collapsedShape: const Border(),
      initiallyExpanded: isAnyActive,
      children:
          subMenus.map((subMenu) {
            final isActive = activeMenu == subMenu;
            return ListTile(
              contentPadding: const EdgeInsets.only(left: 64, right: 16),
              title: Text(
                subMenu,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  color:
                      isActive
                          ? (isDark ? Colors.white : charcoal)
                          : (isDark ? Colors.white60 : Colors.black54),
                ),
              ),
              selected: isActive,
              onTap: () => onMenuSelected(subMenu),
            );
          }).toList(),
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
        builder:
            (context) => EditMentorScreen(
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

              // ── Kategori: Profil Pondok ───────────────────────────────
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
                          Icons.edit_outlined,
                          size: 18,
                          color: accentColor,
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
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: isDark ? Colors.white38 : Colors.black38,
                    ),
                    onTap: () {},
                    isDark: isDark,
                  ),
                  _buildSettingsTile(
                    label: 'Website & Kontak',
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

              // ── Kategori: Akses & Sistem ──────────────────────────────
              _buildSettingsCategory(
                title: 'Akses & Sistem',
                icon: Icons.security_rounded,
                accentColor: Colors.blue,
                isDark: isDark,
                children: [
                  _buildSettingsTile(
                    label: 'Hierarki & Akses Peran',
                    subLabel: 'Konfigurasi tingkatan & izin role',
                    trailing: Icon(
                      Icons.account_tree_rounded,
                      color: accentColor,
                      size: 20,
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
                        trailing: Switch(
                          value: mode,
                          activeColor: Colors.amber,
                          onChanged: (v) {
                            showDialog(
                              context: context,
                              barrierColor: Colors.black.withValues(alpha: 0.8),
                              builder:
                                  (_) => MaintenanceModeDialog(
                                    isActivating: v,
                                    onConfirm: () {
                                      context.read<AccessCubit>()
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

              // ── Kategori: Aplikasi ───────────────────────────────────────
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
                      onChanged:
                          (v) => context.read<ThemeCubit>().setTheme(
                            v ? ThemeMode.dark : ThemeMode.light,
                          ),
                    ),
                    isDark: isDark,
                  ),
                  _buildSettingsTile(
                    label: 'Warna Aksen',
                    trailing: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: accentColor,
                        shape: BoxShape.circle,
                      ),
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
                      Colors.blue,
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

              // ── Permission Configuration Section ──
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
                              Colors.blue,
                              access.mentorCanEditSantri,
                              isDark,
                              (v) => context.read<AccessCubit>().togglePermission('mentorCanEditSantri', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Hapus Data Santri',
                              Icons.delete_sweep_rounded,
                              Colors.redAccent,
                              access.mentorCanDeleteSantri,
                              isDark,
                              (v) => context.read<AccessCubit>().togglePermission('mentorCanDeleteSantri', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Input Setoran',
                              Icons.menu_book_rounded,
                              Colors.green,
                              access.mentorCanInputSetoran,
                              isDark,
                              (v) => context.read<AccessCubit>().togglePermission('mentorCanInputSetoran', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Transfer Santri',
                              Icons.sync_alt_rounded,
                              Colors.orange,
                              access.mentorCanTransferSantri,
                              isDark,
                              (v) => context.read<AccessCubit>().togglePermission('mentorCanTransferSantri', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Lihat Keuangan',
                              Icons.account_balance_wallet_rounded,
                              Colors.teal,
                              access.mentorCanViewFinancials,
                              isDark,
                              (v) => context.read<AccessCubit>().togglePermission('mentorCanViewFinancials', v),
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
                              (v) => context.read<AccessCubit>().togglePermission('adminCanExportData', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Reset Password',
                              Icons.lock_reset_rounded,
                              Colors.deepOrange,
                              access.adminCanResetPasswords,
                              isDark,
                              (v) => context.read<AccessCubit>().togglePermission('adminCanResetPasswords', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Kelola Pengumuman',
                              Icons.campaign_rounded,
                              Colors.pinkAccent,
                              access.adminCanManageAnnouncements,
                              isDark,
                              (v) => context.read<AccessCubit>().togglePermission('adminCanManageAnnouncements', v),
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
                              Colors.blue,
                              access.mentorCanEditSantri,
                              isDark,
                              (v) => context.read<AccessCubit>().togglePermission('mentorCanEditSantri', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Hapus Data Santri',
                              Icons.delete_sweep_rounded,
                              Colors.redAccent,
                              access.mentorCanDeleteSantri,
                              isDark,
                              (v) => context.read<AccessCubit>().togglePermission('mentorCanDeleteSantri', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Input Setoran',
                              Icons.menu_book_rounded,
                              Colors.green,
                              access.mentorCanInputSetoran,
                              isDark,
                              (v) => context.read<AccessCubit>().togglePermission('mentorCanInputSetoran', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Transfer Santri',
                              Icons.sync_alt_rounded,
                              Colors.orange,
                              access.mentorCanTransferSantri,
                              isDark,
                              (v) => context.read<AccessCubit>().togglePermission('mentorCanTransferSantri', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Lihat Keuangan',
                              Icons.account_balance_wallet_rounded,
                              Colors.teal,
                              access.mentorCanViewFinancials,
                              isDark,
                              (v) => context.read<AccessCubit>().togglePermission('mentorCanViewFinancials', v),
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
                              (v) => context.read<AccessCubit>().togglePermission('adminCanExportData', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Reset Password',
                              Icons.lock_reset_rounded,
                              Colors.deepOrange,
                              access.adminCanResetPasswords,
                              isDark,
                              (v) => context.read<AccessCubit>().togglePermission('adminCanResetPasswords', v),
                            ),
                            _buildPermissionCardHierarki(
                              'Kelola Pengumuman',
                              Icons.campaign_rounded,
                              Colors.pinkAccent,
                              access.adminCanManageAnnouncements,
                              isDark,
                              (v) => context.read<AccessCubit>().togglePermission('adminCanManageAnnouncements', v),
                            ),
                          ],
                        ),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: 80),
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
              Transform.scale(
                scale: 0.8,
                child: Switch(
                  value: isEnabled,
                  onChanged: onChanged,
                  activeColor: color,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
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
      builder:
          (ctx) => Dialog(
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
                        fillColor:
                            isDark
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

// ── Simple data holder for a single personalia field ─────────────────────────
// ── REDUNDANT CLASSES REMOVED (Relocated to admin_common_widgets.dart) ──
