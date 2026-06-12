import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/widgets/solarium_background.dart';
import 'package:smartsantren/core/widgets/solarium_floating_bottom_nav.dart';
import 'package:smartsantren/core/widgets/solarium_hero_app_bar.dart';
import 'package:smartsantren/core/widgets/solarium_state_widgets.dart';
import 'package:smartsantren/core/widgets/smartsantren_logo.dart';
import 'package:smartsantren/features/mentor/data/models/santri_model.dart';
import 'package:smartsantren/features/mentor/domain/entities/santri_extensions.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartsantren/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:smartsantren/features/profile/presentation/pages/app_preferences_page.dart';
import 'package:smartsantren/features/profile/presentation/pages/profile_settings_page.dart';
import 'package:smartsantren/core/widgets/logout_confirmation_dialog.dart';
import 'package:smartsantren/core/widgets/solarium_route.dart';
import '../cubit/santri_cubit.dart';
import '../cubit/santri_dashboard_state.dart';
import '../widgets/santri_dashboard_sections.dart';

class SantriDashboardPage extends StatefulWidget {
  const SantriDashboardPage({super.key});

  @override
  State<SantriDashboardPage> createState() => _SantriDashboardPageState();
}

class _SantriDashboardPageState extends State<SantriDashboardPage> {
  int _currentIndex = 0;
  int _prevIndex = 0;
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
          return const SolariumStateScaffold(
            child: SolariumLoadingState(
              title: 'Menyiapkan dashboard santri',
              subtitle: 'Menyusun progres hafalan, tilawah, dan ibadah harian.',
            ),
          );
        }
        if (santriState is SantriDashboardError) {
          return SolariumStateScaffold(
            child: SolariumErrorState(
              title: 'Dashboard santri belum bisa dimuat',
              subtitle: santriState.message,
              actionLabel: 'Muat ulang',
              onAction: () => context.read<SantriCubit>().loadSantri(),
            ),
          );
        }
        final santri = (santriState as SantriDashboardLoaded).santri;
        return _buildDashboard(context, santri);
      },
    );
  }

  Widget _buildDashboard(BuildContext context, SantriModel santri) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = theme.colorScheme.primary;

    final isDesktop = MediaQuery.of(context).size.width > 800;

    void handleMenuSelect(int index) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _prevIndex = _currentIndex;
            _currentIndex = index;
          });
        }
      });
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      extendBody: false,
      bottomNavigationBar:
          isDesktop
              ? null
              : SolariumFloatingBottomNav(
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeInOutQuart,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    reverseDuration: const Duration(milliseconds: 300),
                    transitionBuilder:
                        (child, anim) => SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 1),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: anim,
                              curve: Curves.easeInOutQuart,
                            ),
                          ),
                          child: ScaleTransition(
                            scale: Tween<double>(
                              begin: 0.9,
                              end: 1.0,
                            ).animate(anim),
                            child: FadeTransition(opacity: anim, child: child),
                          ),
                        ),
                    child: _buildBottomNav(
                      isDark,
                      accentColor,
                      handleMenuSelect,
                    ),
                  ),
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
                              context,
                              isDark,
                              accentColor,
                              handleMenuSelect,
                            ),
                          )
                          : const SizedBox.shrink(
                            key: ValueKey('sidebar_none'),
                          ),
                ),
              ),
            ),

            // ── Main Content ──
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                switchInCurve: Curves.easeInOutCubicEmphasized,
                switchOutCurve: Curves.easeInOutCubicEmphasized,
                transitionBuilder: (child, animation) {
                  final bool isEntering = child.key == ValueKey(_currentIndex);
                  final bool goingRight = _currentIndex >= _prevIndex;

                  double beginX = goingRight ? 0.15 : -0.15;
                  if (!isEntering) beginX = -beginX;

                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: Offset(beginX, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: CustomScrollView(
                  key: ValueKey(_currentIndex),
                  slivers: [
                    SolariumHeroAppBar(
                      name: santri.name,
                      greeting: 'Assalamu\'alaikum,',
                      isDark: isDark,
                      isDesktop: isDesktop,
                      accentColor: accentColor,
                      expandedHeight: isDesktop ? 130 : 180,
                      badges: [
                        SolariumHeroBadge(
                          value:
                              '${(santri.cumulativeProgress * 100).toStringAsFixed(0)}%',
                          label: 'Hafalan',
                          accentColor: accentColor,
                          isDark: isDark,
                        ),
                        SolariumHeroBadge(
                          value: '${santri.history.length}',
                          label: 'Setoran',
                          accentColor: accentColor,
                          isDark: isDark,
                        ),
                      ],
                      actions: [
                        IconButton(
                          tooltip: 'Profil',
                          onPressed: () => _openProfile(context),
                          icon: const Icon(Icons.person_outline_rounded),
                        ),
                        IconButton(
                          tooltip: 'Log out',
                          onPressed: () => _confirmLogout(context),
                          icon: const Icon(Icons.logout_rounded),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                    if (_currentIndex == 0)
                      ...buildSantriHafalanSlivers(
                        context: context,
                        isDark: isDark,
                        accentColor: accentColor,
                        santri: santri,
                      ),
                    if (_currentIndex == 1)
                      ...buildSantriTadarusSlivers(
                        context: context,
                        isDark: isDark,
                        accentColor: accentColor,
                        santri: santri,
                      ),
                    if (_currentIndex == 2)
                      ...buildSantriSholatSlivers(
                        context: context,
                        isDark: isDark,
                        accentColor: accentColor,
                        santri: santri,
                      ),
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav(
    bool isDark,
    Color accentColor,
    Function(int) onSelect,
  ) {
    return SolariumCurvedBottomNav(
      items: const [
        SolariumCurvedBottomNavItem(
          icon: Icons.menu_book_rounded,
          label: 'Hafalan',
        ),
        SolariumCurvedBottomNavItem(
          icon: Icons.chrome_reader_mode_rounded,
          label: 'Tilawah',
        ),
        SolariumCurvedBottomNavItem(
          icon: Icons.mosque_rounded,
          label: 'Sholat',
        ),
      ],
      selectedIndex: _currentIndex,
      onTap: onSelect,
      isDark: isDark,
      accentColor: accentColor,
    );
  }

  Widget _buildSidebar(
    BuildContext context,
    bool isDark,
    Color accentColor,
    Function(int) onTap,
  ) {
    final charcoal = const Color(0xFF1C1917);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              // App Logo
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 50, 24, 32),
                child: Row(
                  children: [
                    const SmartSantrenLogo(width: 40, height: 40),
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
                subMenus: ['Hafalan', 'Tilawah', 'Sholat'],
                currentIndex: _currentIndex,
                onIndexChanged: (idx) => onTap(idx),
                accentColor: accentColor,
              ),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 24,
                ),
                child: Divider(
                  height: 1,
                  color:
                      isDark
                          ? Colors.white10
                          : Colors.black.withValues(alpha: 0.05),
                ),
              ),

              _buildSidebarItem(
                isDark: isDark,
                icon: Icons.person_outline_rounded,
                title: 'Profil Saya',
                isActive: false,
                onTap: () {
                  _openProfile(context);
                },
                accentColor: accentColor,
              ),
              _buildSidebarItem(
                isDark: isDark,
                icon: Icons.tune_rounded,
                title: 'Preferensi Aplikasi',
                isActive: false,
                onTap: () {
                  _openPreferences(context);
                },
                accentColor: accentColor,
              ),
              _buildSidebarItem(
                isDark: isDark,
                icon: Icons.logout_rounded,
                title: 'Log Out',
                isActive: false,
                onTap: () => _confirmLogout(context),
                accentColor: Colors.redAccent,
              ),
            ],
          ),
        ),
        // Copyright notice
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Text(
            '© 2026 SmartSantren — All Rights Reserved. Dikembangkan untuk modernisasi pesantren.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 8,
              color: isDark ? Colors.white24 : Colors.black38,
              height: 1.3,
            ),
            textAlign: TextAlign.center,
          ),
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
    final subMenuIndices = [0, 1, 2]; // Map to Hafalan, Tilawah, Sholat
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
                    ? accentColor.withValues(alpha: isDark ? 0.12 : 0.08)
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

  void _openProfile(BuildContext context) {
    pushSolariumPage(context, const ProfileSettingsPage());
  }

  void _openPreferences(BuildContext context) {
    pushSolariumPage(context, const AppPreferencesPage());
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (dialogContext) => LogoutConfirmationDialog(
            onConfirm: () => context.read<AuthCubit>().logout(),
          ),
    );
  }
}
