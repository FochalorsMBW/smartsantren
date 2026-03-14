import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:smartsantren/core/widgets/solarium_background.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';
import 'package:smartsantren/features/mentor/data/models/santri_model.dart';
import 'package:smartsantren/features/mentor/domain/entities/santri_extensions.dart';
import 'package:smartsantren/core/utils/quran_data.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartsantren/core/theme/theme_cubit.dart';
import '../widgets/santri_tadarus_dialog.dart';
import '../widgets/santri_sholat_dialog.dart';
import 'package:smartsantren/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:smartsantren/features/profile/presentation/pages/profile_settings_page.dart';
import 'package:smartsantren/core/widgets/logout_confirmation_dialog.dart';
import '../cubit/santri_cubit.dart';
import '../cubit/santri_dashboard_state.dart';
import 'package:smartsantren/core/widgets/gooey_bottom_nav.dart';
import 'package:smartsantren/core/widgets/solarium_theme_reveal.dart';

class SantriDashboardPage extends StatefulWidget {
  const SantriDashboardPage({Key? key}) : super(key: key);

  @override
  State<SantriDashboardPage> createState() => _SantriDashboardPageState();
}

class _SantriDashboardPageState extends State<SantriDashboardPage> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SantriCubit, SantriDashboardState>(
      builder: (context, santriState) {
        if (santriState is SantriDashboardLoading ||
            santriState is SantriDashboardInitial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (santriState is SantriDashboardError) {
          return Scaffold(body: Center(child: Text(santriState.message)));
        }
        final santri = (santriState as SantriDashboardLoaded).santri;
        return _buildDashboard(context, santri);
      },
    );
  }

  Widget _buildDashboard(BuildContext context, SantriModel santri) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final deepGreen = const Color(0xFF1B5E20);
    final accentColor = isDark ? Colors.greenAccent : deepGreen;

    final isDesktop = MediaQuery.of(context).size.width > 800;

    void handleMenuSelect(int index) {
      setState(() {
        _currentIndex = index;
      });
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
              ? const SizedBox.shrink()
              : _buildBottomNav(isDark, deepGreen, accentColor, handleMenuSelect),
        ),
      ),
      body: SolariumBackground(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Sidebar Nav: Desktop ──
            AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOutQuart,
              width: isDesktop ? 260 : 0,
              decoration: const BoxDecoration(color: Colors.transparent),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 0),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(-0.2, 0),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutQuart)),
                      child: child,
                    ),
                  ),
                  child: isDesktop
                      ? KeyedSubtree(
                          key: const ValueKey('sidebar_active'),
                          child: _buildSidebar(context, isDark, accentColor, handleMenuSelect),
                        )
                      : const SizedBox.shrink(key: ValueKey('sidebar_none')),
                ),
              ),
            ),

            // ── Main Content ──
            Expanded(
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
                  key: ValueKey(_currentIndex),
                  slivers: [
                    SliverAppBar(
                      pinned: true,
                      expandedHeight: 280,
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      automaticallyImplyLeading: false,
                      leading: null,
                      actions: [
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
                                    isDark ? ThemeMode.light : ThemeMode.dark,
                                  );
                                }
                              },
                            );
                          },
                        ),
                        PopupMenuButton<String>(
                          offset: const Offset(0, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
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
                            if (value == 'profile' || value == 'settings') {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ProfileSettingsPage(),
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
                                        style: GoogleFonts.plusJakartaSans(fontSize: 14),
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
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                          child: Container(
                            margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white24, width: 2),
                            ),
                            child: CircleAvatar(
                              radius: 16,
                              backgroundImage: NetworkImage(
                                'https://ui-avatars.com/api/?name=${santri.name}&background=1B5E20&color=fff',
                              ),
                            ),
                          ),
                        ),
                      ],
                      flexibleSpace: FlexibleSpaceBar(
                        collapseMode: CollapseMode.pin,
                        background: _buildHeroHeader(
                          context,
                          isDark,
                          deepGreen,
                          accentColor,
                          santri,
                        ),
                      ),
                    ),
                    if (_currentIndex == 0) ..._buildSliverHafalan(context, isDark, accentColor, santri),
                    if (_currentIndex == 1) ..._buildSliverTadarus(context, isDark, accentColor, santri),
                    if (_currentIndex == 2) ..._buildSliverSholat(context, isDark, accentColor, santri),
                    const SliverPadding(padding: EdgeInsets.only(bottom: 150)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav(
    bool isDark,
    Color deepGreen,
    Color accentColor,
    Function(int) onSelect,
  ) {
    return GooeyBottomNav(
      currentIndex: _currentIndex,
      onIndexChanged: onSelect,
      accentColor: accentColor,
      isDark: isDark,
      items: [
        GooeyNavItem(
          icon: Icons.menu_book_rounded,
          selectedIcon: Icons.menu_book_rounded,
          label: 'Hafalan',
        ),
        GooeyNavItem(
          icon: Icons.chrome_reader_mode_rounded,
          selectedIcon: Icons.chrome_reader_mode_rounded,
          label: 'Tadarus',
        ),
        GooeyNavItem(
          icon: Icons.mosque_rounded,
          selectedIcon: Icons.mosque_rounded,
          label: 'Sholat',
        ),
      ],
    );
  }

  Widget _buildSidebar(
    BuildContext context,
    bool isDark,
    Color accentColor,
    Function(int) onTap,
  ) {
    final charcoal = const Color(0xFF1C1917);
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // App Logo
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
                  color: isDark ? Colors.white : charcoal,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),

        // ── IBADAH SECTION ──
        _buildExpansionMenu(
          isDark: isDark,
          icon: Icons.mosque_rounded,
          title: 'Aktivitas Ibadah',
          subMenus: ['Hafalan', 'Tadarus', 'Sholat'],
          currentIndex: _currentIndex,
          onIndexChanged: (idx) => onTap(idx),
          accentColor: accentColor,
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Divider(
            height: 1,
            color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
          ),
        ),

        _buildSidebarItem(
          isDark: isDark,
          icon: Icons.person_outline_rounded,
          title: 'Profil',
          isActive: false,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileSettingsPage()),
            );
          },
          accentColor: accentColor,
        ),
        _buildSidebarItem(
          isDark: isDark,
          icon: Icons.logout_rounded,
          title: 'Log Out',
          isActive: false,
          onTap: () {
            showDialog(
              context: context,
              builder:
                  (dCtx) => LogoutConfirmationDialog(
                    onConfirm: () => context.read<AuthCubit>().logout(),
                  ),
            );
          },
          accentColor: Colors.redAccent,
        ),
      ],
    );
  }

  Widget _buildExpansionMenu({
    required bool isDark,
    required IconData icon,
    required String title,
    required List<String> subMenus,
    required int currentIndex,
    required Function(int) onIndexChanged,
    required Color accentColor,
  }) {
    final subMenuIndices = [0, 1, 2]; // Map to Hafalan, Tadarus, Sholat
    final isAnyActive = subMenuIndices.contains(currentIndex);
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
      shape: const Border(),
      collapsedShape: const Border(),
      initiallyExpanded: isAnyActive,
      children:
          subMenus.asMap().entries.map((entry) {
            final idx = entry.key;
            final label = entry.value;
            final isActive = currentIndex == idx;
            return ListTile(
              contentPadding: const EdgeInsets.only(left: 64, right: 16),
              title: Text(
                label,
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
              onTap: () => onIndexChanged(idx),
            );
          }).toList(),
    );
  }

  Widget _buildSidebarItem({
    required bool isDark,
    required IconData icon,
    required String title,
    required bool isActive,
    required VoidCallback onTap,
    required Color accentColor,
  }) {
    final charcoal = const Color(0xFF1C1917);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color:
                isActive
                    ? accentColor.withOpacity(isDark ? 0.12 : 0.08)
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 22,
                color:
                    isActive
                        ? accentColor
                        : (isDark ? Colors.white60 : Colors.black45),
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

  List<Widget> _buildSliverHafalan(BuildContext context, bool isDark, Color accentColor, SantriModel santri) {
    return [
      _buildHafalanTab(context, isDark, accentColor, santri),
    ];
  }

  List<Widget> _buildSliverTadarus(BuildContext context, bool isDark, Color accentColor, SantriModel santri) {
    return [
      _buildTadarusTab(context, isDark, accentColor, santri),
    ];
  }

  List<Widget> _buildSliverSholat(BuildContext context, bool isDark, Color accentColor, SantriModel santri) {
    return [
      _buildSholatTab(context, isDark, accentColor, santri),
    ];
  }

  Widget _buildTadarusTab(
    BuildContext context,
    bool isDark,
    Color accentColor,
    SantriModel santri,
  ) {
    return CustomScrollView(
      slivers: [
        // ─── Stat Cards Tadarus ──────────────────────────────────────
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
                  '5 Hari', // Mock Streak
                  Icons.local_fire_department,
                  Colors.deepOrange,
                ),
              ],
            ),
          ),
        ),

        // ─── Progress Khatam Banner ──────────────────────────────────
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

        // ─── Action Button (Log Tadarus) ─────────────────────────────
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
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Berhasil mencatat Tadarus: \n${result.surahName} (Ayat ${result.ayat})',
                      ),
                      backgroundColor: Colors.green,
                    ),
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
                foregroundColor: isDark ? Colors.black : Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),

        SliverToBoxAdapter(child: const SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildSholatTab(
    BuildContext context,
    bool isDark,
    Color accentColor,
    SantriModel santri,
  ) {
    return CustomScrollView(
      slivers: [
        // ─── Stat Cards Sholat ───────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                _statCard(
                  context,
                  isDark,
                  'Disiplin',
                  '${(santri.sholatProgress * 100).toStringAsFixed(0)}%',
                  Icons.mosque,
                  accentColor,
                ),
                const SizedBox(width: 10),
                _statCard(
                  context,
                  isDark,
                  'Jamaah',
                  '80%', // Mock logic for Jamaah
                  Icons.people_alt,
                  Colors.blueAccent,
                ),
              ],
            ),
          ),
        ),

        // ─── Checklist Sholat Wajib Hari Ini ─────────────────────────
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
                            color: accentColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Sholat Wajib',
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
                  const Divider(height: 1, thickness: 1),
                  _buildSholatTile(
                    'Subuh',
                    '2 Rakaat',
                    Icons.nights_stay,
                    Colors.indigo,
                    isDark,
                    true,
                  ),
                  const Divider(height: 1, thickness: 1),
                  _buildSholatTile(
                    'Dzuhur',
                    '4 Rakaat',
                    Icons.wb_sunny,
                    Colors.orange,
                    isDark,
                    true,
                  ),
                  const Divider(height: 1, thickness: 1),
                  _buildSholatTile(
                    'Ashar',
                    '4 Rakaat',
                    Icons.cloud,
                    Colors.lightBlue,
                    isDark,
                    false,
                  ),
                  const Divider(height: 1, thickness: 1),
                  _buildSholatTile(
                    'Maghrib',
                    '3 Rakaat',
                    Icons.wb_twilight,
                    Colors.deepOrange,
                    isDark,
                    false,
                  ),
                  const Divider(height: 1, thickness: 1),
                  _buildSholatTile(
                    'Isya',
                    '4 Rakaat',
                    Icons.nightlight_round,
                    Colors.deepPurple,
                    isDark,
                    false,
                  ),
                ],
              ),
            ),
          ),
        ),

        // ─── Laporan Sholat Button ───────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: ElevatedButton.icon(
              onPressed: () async {
                final result = await showDialog<Map<String, bool>>(
                  context: context,
                  builder: (context) => SantriSholatDialog(santri: santri),
                );

                if (!context.mounted) return;
                if (result != null) {
                  context.read<SantriCubit>().addSholatRecord(result);
                  int count = result.values.where((v) => v).length;
                  if (count > 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'MasyaAllah! Kamu telah melaksanakan $count Sholat Sunnah hari ini.',
                        ),
                        backgroundColor: Colors.green,
                      ),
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

        SliverToBoxAdapter(child: const SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildSholatTile(
    String name,
    String subtitle,
    IconData icon,
    Color color,
    bool isDark,
    bool isDone,
  ) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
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
      trailing: Checkbox(
        value: isDone,
        onChanged: (val) {
          // Stateful log updates will go here
        },
        activeColor: Colors.green,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
    );
  }

  Widget _buildHafalanTab(
    BuildContext context,
    bool isDark,
    Color accentColor,
    SantriModel santri,
  ) {
    return CustomScrollView(
      slivers: [
        // ─── Stat Cards ──────────────────────────────────────────────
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
                  '24',
                  Icons.menu_book_outlined,
                  accentColor,
                ),
                const SizedBox(width: 10),
                _statCard(
                  context,
                  isDark,
                  'Rata-rata',
                  'A',
                  Icons.grade_outlined,
                  accentColor,
                ),
              ],
            ),
          ),
        ),

        // ─── Progress Chart ──────────────────────────────────────────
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
                          color: accentColor.withOpacity(0.12),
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
                  SizedBox(height: 200, child: ProgressChart(santri: santri)),
                ],
              ),
            ),
          ),
        ),

        // ─── Target Surah List ───────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 24, bottom: 8),
            child: _buildSurahTargetsList(context, isDark, santri),
          ),
        ),

        // ─── Riwayat Setoran ─────────────────────────────────────────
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
      ],
    );
  }

  Widget _buildHeroHeader(
    BuildContext context,
    bool isDark,
    Color deepGreen,
    Color accentColor,
    SantriModel santri,
  ) {
    // Show active target details if available
    SurahProgress? activeProgress;
    if (santri.progressList.isNotEmpty) {
      activeProgress = santri.progressList.firstWhere(
        (p) => !p.isCompleted,
        orElse: () => santri.progressList.last,
      );
    }
    final surah =
        activeProgress != null
            ? QuranData.getSurahByName(activeProgress.surahName)
            : null;
    final maxAyahs = surah?.numberOfAyahs ?? 0;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors:
              isDark
                  ? [
                    const Color(0xFF1B5E20).withOpacity(0.85),
                    const Color(0xFF2E7D32).withOpacity(0.7),
                  ]
                  : [
                    deepGreen.withOpacity(0.92),
                    const Color(0xFF388E3C).withOpacity(0.85),
                  ],
        ),
      ),
      child: Stack(
        children: [
          // Subtle glass orb inside header
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.07),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Salam
                  Text(
                    'Assalamu\'alaikum Warahmatullahi Wabarakatuh',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white54,
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Marhaban greeting
                  Text(
                    'Marhaban, ${santri.name}!',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Role badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Text(
                      'Santri · SmartSantren',
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Target info
                  Text(
                    'Target Hafalan',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white60,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    activeProgress != null
                        ? '${activeProgress.surahName} — Ayat ${activeProgress.completedAyahs} dari $maxAyahs'
                        : 'Belum ada target active',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: activeProgress?.progress ?? 0.0,
                      minHeight: 7,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    activeProgress != null
                        ? '${(activeProgress.progress * 100).toStringAsFixed(0)}% tercapai'
                        : '0% tercapai',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white70,
                      fontSize: 12,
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

  Widget _buildSurahTargetsList(
    BuildContext context,
    bool isDark,
    SantriModel santri,
  ) {
    if (santri.progressList.isEmpty) return const SizedBox.shrink();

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
        ...santri.progressList.map((progress) {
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
                              ? Colors.green.withOpacity(0.1)
                              : Colors.orange.withOpacity(0.1),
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
                              valueColor: AlwaysStoppedAnimation<Color>(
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
        }).toList(),
      ],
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
    final bool isSelesai = log.grade != '-';
    String formattedDate = '${log.date.day}/${log.date.month}/${log.date.year}';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: SolariumSurface(
        margin: EdgeInsets.zero,
        padding: EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor:
                  isSelesai
                      ? Colors.green.withOpacity(0.1)
                      : Colors.amber.withOpacity(0.1),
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
                        ? Colors.green.withOpacity(0.1)
                        : Colors.grey.withOpacity(0.1),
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
}

/// FlChart Interactive Progress Chart
class ProgressChart extends StatelessWidget {
  final SantriModel santri;

  const ProgressChart({Key? key, required this.santri}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lineColor = isDark ? Colors.greenAccent : const Color(0xFF1B5E20);

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine:
              (v) =>
                  FlLine(color: Colors.grey.withOpacity(0.15), strokeWidth: 1),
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
                final labels = {1: 'Mg 1', 3: 'Mg 2', 5: 'Mg 3', 7: 'Mg 4'};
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
              reservedSize: 32,
              getTitlesWidget:
                  (v, m) => SideTitleWidget(
                    axisSide: m.axisSide,
                    child: Text(
                      '${v.toInt()}%',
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
            spots: const [
              FlSpot(0, 0),
              FlSpot(2, 20),
              FlSpot(4, 55),
              FlSpot(6, 75),
              FlSpot(8, 80),
            ],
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
                  lineColor.withOpacity(0.3),
                  lineColor.withOpacity(0.0),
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
}
