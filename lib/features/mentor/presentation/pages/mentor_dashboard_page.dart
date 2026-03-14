import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:easy_debounce/easy_debounce.dart';
import 'package:smartsantren/core/widgets/solarium_background.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';
import 'package:smartsantren/core/theme/theme_cubit.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import 'package:smartsantren/core/access/access_cubit.dart';
import '../../../../core/widgets/logout_confirmation_dialog.dart';
import '../../../profile/presentation/pages/profile_settings_page.dart';
import '../../../notifications/presentation/widgets/notification_button.dart';
import '../../../../core/widgets/solarium_theme_reveal.dart';
import '../../../../core/widgets/gooey_bottom_nav.dart';

// --- DATA DRIVEN CUBIT ---
import '../../data/models/santri_model.dart';
import '../../domain/entities/santri_extensions.dart';
import '../../domain/repositories/santri_repository.dart';
import '../../data/repositories/santri_repository_impl.dart';
import '../cubit/mentor_cubit.dart';
import '../cubit/mentor_state.dart';
import './santri_detail_page.dart';
import '../widgets/mentor_add_santri_dialog.dart';
import '../widgets/mentor_progress_dialog.dart';
import 'package:flutter/services.dart';
import 'package:smartsantren/core/widgets/solarium_toast.dart';
import 'package:smartsantren/core/utils/pdf_generator.dart';

String _getMentorGreetingName(BuildContext context) {
  final authState = context.read<AuthCubit>().state;
  if (authState is Authenticated && authState.user.name.isNotEmpty) {
    return authState.user.name;
  }
  return 'Ustadz';
}

/// Dashboard Utama Role Mentor
/// Fitur tersulit: Menampilkan list santri (Lazy Loading/Shimmer),
/// Memberikan aksi Input Setoran, Nilai, dan Target per santri.
/// Layout Adaptif & Material 3 dengan skema warna Deep Green.
class MentorDashboardPage extends StatefulWidget {
  const MentorDashboardPage({Key? key}) : super(key: key);

  @override
  State<MentorDashboardPage> createState() => _MentorDashboardPageState();
}

class _MentorDashboardPageState extends State<MentorDashboardPage> {
  late MentorCubit _mentorCubit;
  String _activeMenu = 'Overview';
  String _penerimaanFilterPeriod = 'semua';
  String? _penerimaanFilterSantriId;
  String _penerimaanFilterType = 'semua';

  @override
  void initState() {
    super.initState();
    // Ambil mentor ID dari AuthCubit
    final authState = context.read<AuthCubit>().state;
    String mentorId = '2'; // Default fallback demo
    if (authState is Authenticated) {
      mentorId = authState.user.id;
    }
    _mentorCubit = MentorCubit(SantriRepositoryImpl(), mentorId)
      ..fetchSantriList();
  }

  @override
  void dispose() {
    EasyDebounce.cancel('mentor-search');
    _mentorCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _mentorCubit,
      child: _MentorDashboardView(
        activeMenu: _activeMenu,
        onMenuSelected: (menu) {
          setState(() {
            _activeMenu = menu;
          });
          if (Scaffold.of(context).isDrawerOpen) {
            Navigator.pop(context);
          }
        },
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

class _MentorDashboardView extends StatelessWidget {
  final String activeMenu;
  final Function(String) onMenuSelected;
  final String penerimaanFilterPeriod;
  final String? penerimaanFilterSantriId;
  final String penerimaanFilterType;
  final void Function(String period, String? santriId, String type)
  onPenerimaanFilterChanged;

  const _MentorDashboardView({
    Key? key,
    required this.activeMenu,
    required this.onMenuSelected,
    this.penerimaanFilterPeriod = 'semua',
    this.penerimaanFilterSantriId,
    this.penerimaanFilterType = 'semua',
    required this.onPenerimaanFilterChanged,
  }) : super(key: key);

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
    return BlocBuilder<AccessCubit, AccessState>(
      builder: (context, access) {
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
          // floatingActionButton removed as per user request to avoid redundancy
          body: SolariumBackground(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Sidebar Nav ──
                AnimatedContainer(
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeInOutQuart,
                  width: isDesktop ? 260 : 0,
                  decoration: const BoxDecoration(color: Colors.transparent),
                  clipBehavior: Clip.antiAlias,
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

                // ── Main Dashboard Content ──
                Expanded(
                  child: BlocBuilder<MentorCubit, MentorState>(
                    builder: (context, state) {
                      bool isLoading = state is MentorLoading || state is MentorInitial;
                      List<SantriModel> santriList = [];

                      if (state is MentorLoaded) {
                        santriList = state.santriList;
                      }

                      return RefreshIndicator(
                        onRefresh:
                            () async => context.read<MentorCubit>().fetchSantriList(),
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
                        // ── Solarium SliverAppBar with gradient hero ─────────────
                        SliverAppBar(
                          pinned: true,
                          expandedHeight: 200,
                          backgroundColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          automaticallyImplyLeading: false,
                          leading: null,
                          actions: [
                            const NotificationButton(),
                            // Profile Avatar (Clickable Menu)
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
                                          onConfirm: () {
                                            context.read<AuthCubit>().logout();
                                          },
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
                                            'Profil',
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
                                            'Settings',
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
                                margin: const EdgeInsets.only(right: 12),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white24, width: 2),
                                ),
                                child: CircleAvatar(
                                  radius: 16,
                                  backgroundImage: ResizeImage(
                                    const NetworkImage(
                                      'https://ui-avatars.com/api/?name=Ustadz+Fulan&background=1B5E20&color=fff',
                                    ),
                                    width: 96,
                                    height: 96,
                                  ),
                                ),
                              ),
                            ),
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
                          ],
                          flexibleSpace: FlexibleSpaceBar(
                            collapseMode: CollapseMode.pin,
                            background: RepaintBoundary(
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors:
                                        isDark
                                            ? [
                                              const Color(
                                                0xFF1B5E20,
                                              ).withOpacity(0.85),
                                              const Color(
                                                0xFF2E7D32,
                                              ).withOpacity(0.7),
                                            ]
                                            : [
                                              deepGreen.withOpacity(0.92),
                                              const Color(
                                                0xFF388E3C,
                                              ).withOpacity(0.85),
                                            ],
                                  ),
                                ),
                                child: Stack(
                                  children: [
                                    Positioned(
                                      right: -40,
                                      top: -40,
                                      child: Container(
                                        width: 200,
                                        height: 200,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white.withOpacity(0.06),
                                        ),
                                      ),
                                    ),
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
                                              opacity < 0.3
                                                  ? 0.0
                                                  : (opacity - 0.3) / 0.7,
                                          child: SafeArea(
                                            child: Padding(
                                              padding: const EdgeInsets.fromLTRB(
                                                20,
                                                16,
                                                20,
                                                24,
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.end,
                                                children: [
                                                  // Salam
                                                  Text(
                                                    'Assalamu\'alaikum Warahmatullahi Wabarakatuh',
                                                    style:
                                                        GoogleFonts.plusJakartaSans(
                                                          color: Colors.white54,
                                                          fontSize: 11,
                                                          fontStyle: FontStyle.italic,
                                                        ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  // Marhaban greeting (dinamis dari AuthCubit)
                                                  Text(
                                                    'Marhaban, ${_getMentorGreetingName(context)}!',
                                                    style:
                                                        GoogleFonts.plusJakartaSans(
                                                          color: Colors.white,
                                                          fontSize: 22,
                                                          fontWeight: FontWeight.w800,
                                                          letterSpacing: -0.5,
                                                        ),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  // Count info
                                                  Text(
                                                    '${santriList.length} Santri Bimbingan',
                                                    style:
                                                        GoogleFonts.plusJakartaSans(
                                                          color: Colors.white70,
                                                          fontSize: 13,
                                                          fontWeight: FontWeight.w600,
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
                          ),
                        ),
                        // ── Dynamic Content Router (Sliver-based) ───────────────
                          ..._buildActiveSlivers(
                            context,
                            state,
                            santriList,
                            isLoading,
                            isDark,
                            accentColor,
                            access,
                          ),
                        const SliverPadding(padding: EdgeInsets.only(bottom: 120)),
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
        return _buildOverviewSlivers(
          context,
          state,
          santriList,
          isLoading,
          isDark,
          accentColor,
          access,
        );
      case 'Daftar Bimbingan':
        return _buildDaftarBimbinganSlivers(
          context,
          state,
          santriList,
          isLoading,
          isDark,
          accentColor,
          access,
        );
      case 'Penerimaan Setoran':
        return _buildPenerimaanSetoranSlivers(
          context,
          state,
          santriList,
          isLoading,
          isDark,
          accentColor,
          access,
          penerimaanFilterPeriod,
          penerimaanFilterSantriId,
          penerimaanFilterType,
          onPenerimaanFilterChanged,
        );
      case 'Evaluasi Mingguan':
        return _buildEvaluasiMingguanSlivers(
          context,
          state,
          santriList,
          isLoading,
          isDark,
          accentColor,
          access,
        );
      case 'Rapor Ibadah':
        return _buildRaporIbadahSlivers(
          context,
          state,
          santriList,
          isLoading,
          isDark,
          accentColor,
          access,
        );
      default:
        return _buildDaftarBimbinganSlivers(
          context,
          state,
          santriList,
          isLoading,
          isDark,
          accentColor,
          access,
        );
    }
  }

  // ── OVERVIEW (Opsi 1A: Stat cards + quick actions) ────────────────────────
  List<Widget> _buildOverviewSlivers(
    BuildContext context,
    MentorState state,
    List<SantriModel> santriList,
    bool isLoading,
    bool isDark,
    Color accentColor,
    AccessState access,
  ) {
    if (isLoading) {
      return [_buildLoadingSlivers(accentColor, isDark)];
    }

    final setoranMingguIni = _countSetoranMingguIni(santriList);
    final avgGrade = _avgGradeOverview(santriList);
    final prioritasSantri = _getPrioritasSantri(santriList);

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ringkasan',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: accentColor,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _OverviewStatCard(
                      label: 'Total Santri',
                      value: '${santriList.length}',
                      icon: Icons.people_rounded,
                      color: accentColor,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _OverviewStatCard(
                      label: 'Setoran Minggu Ini',
                      value: '$setoranMingguIni',
                      icon: Icons.history_edu_rounded,
                      color: Colors.blue,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _OverviewStatCard(
                      label: 'Rata-rata Nilai',
                      value: avgGrade,
                      icon: Icons.star_rounded,
                      color: Colors.amber,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Aksi Cepat',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  if (access.mentorCanEditSantri)
                    Expanded(
                      child: _QuickActionButton(
                        icon: Icons.person_add_rounded,
                        label: 'Tambah Santri',
                        accentColor: accentColor,
                        isDark: isDark,
                        onTap: () {
                          showDialog(
                            context: context,
                            builder:
                                (_) => BlocProvider.value(
                                  value: context.read<MentorCubit>(),
                                  child: const MentorAddSantriDialog(),
                                ),
                          );
                        },
                      ),
                    ),
                  if (access.mentorCanEditSantri && access.mentorCanInputSetoran)
                    const SizedBox(width: 10),
                  if (access.mentorCanInputSetoran)
                    Expanded(
                      child: _QuickActionButton(
                        icon: Icons.add_task_rounded,
                        label: 'Input Setoran',
                        accentColor: accentColor,
                        isDark: isDark,
                        onTap:
                            () => _showQuickInputSetoranSheet(
                              context,
                              prioritasSantri,
                              accentColor,
                              isDark,
                            ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Santri Prioritas',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  TextButton(
                    onPressed: () => onMenuSelected('Daftar Bimbingan'),
                    child: Text(
                      'Lihat Semua',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w600,
                        color: accentColor,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      if (prioritasSantri.isEmpty)
        SliverToBoxAdapter(
          child: _buildEmptyState(
            Icons.people_outline,
            'Belum ada santri bimbingan',
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final santri = prioritasSantri[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SolariumCard(
                    margin: EdgeInsets.zero,
                    borderRadius: 20,
                    enableBlur: false,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => BlocProvider.value(
                                value: context.read<MentorCubit>(),
                                child: SantriDetailPage(santri: santri),
                              ),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: accentColor.withOpacity(0.12),
                            backgroundImage:
                                santri.photoUrl.isNotEmpty
                                    ? NetworkImage(santri.photoUrl)
                                    : null,
                            child:
                                santri.photoUrl.isEmpty
                                    ? Icon(
                                      Icons.person,
                                      color: accentColor,
                                      size: 20,
                                    )
                                    : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  santri.name,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Target: ${santri.activeTarget} · ${(santri.cumulativeProgress * 100).toInt()}%',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded, color: accentColor),
                        ],
                      ),
                    ),
                  ),
                );
              },
              childCount:
                  prioritasSantri.length > 5 ? 5 : prioritasSantri.length,
            ),
          ),
        ),
    ];
  }

  String? _daysSinceLastSetoranBadge(SantriModel santri) {
    if (santri.history.isEmpty) return 'Belum pernah';
    final last = santri.history.last.date;
    final days = DateTime.now().difference(last).inDays;
    return days >= 7 ? '$days hari' : null;
  }

  int _countSetoranMingguIni(List<SantriModel> santriList) {
    int count = 0;
    final now = DateTime.now();
    for (final s in santriList) {
      for (final h in s.history) {
        if (now.difference(h.date).inDays <= 7) count++;
      }
    }
    return count;
  }

  String _avgGradeOverview(List<SantriModel> santriList) {
    final allGrades = <String>[];
    for (final s in santriList) {
      for (final h in s.history) {
        final g = h.grade;
        if (g != '-') allGrades.add(g);
      }
    }
    return _avgGrade(allGrades);
  }

  List<SantriModel> _getPrioritasSantri(List<SantriModel> santriList) {
    if (santriList.isEmpty) return [];
    final sorted = List<SantriModel>.from(santriList);
    sorted.sort((a, b) {
      final aLast = a.history.isEmpty ? null : a.history.last.date;
      final bLast = b.history.isEmpty ? null : b.history.last.date;
      if (aLast == null && bLast == null) return 0;
      if (aLast == null) return 1;
      if (bLast == null) return -1;
      return aLast.compareTo(bLast);
    });
    return sorted;
  }

  void _showQuickInputSetoranSheet(
    BuildContext context,
    List<SantriModel> santriList,
    Color accentColor,
    bool isDark,
  ) {
    if (santriList.isEmpty) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder:
          (ctx) => Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pilih Santri untuk Input Setoran',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: accentColor,
                  ),
                ),
                const SizedBox(height: 12),
                ...santriList
                    .take(5)
                    .map(
                      (santri) => ListTile(
                        leading: CircleAvatar(
                          radius: 18,
                          backgroundColor: accentColor.withOpacity(0.12),
                          child: Icon(
                            Icons.person,
                            color: accentColor,
                            size: 18,
                          ),
                        ),
                        title: Text(
                          santri.name,
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          'Target: ${santri.activeTarget}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        trailing: Icon(
                          Icons.add_circle_outline,
                          color: accentColor,
                        ),
                        onTap: () {
                          Navigator.pop(ctx);
                          showDialog<Map<String, dynamic>>(
                            context: context,
                            builder:
                                (_) => MentorProgressDialog(santri: santri),
                          ).then((result) {
                            if (result != null && context.mounted) {
                              context.read<MentorCubit>().updateSantriProgress(
                                santri.id,
                                result,
                              );
                              HapticFeedback.mediumImpact();
                              SolariumToast.showSuccess(
                                context,
                                'Penilaian untuk ${santri.name} berhasil disimpan',
                                fromTop: true,
                              );
                            }
                          });
                        },
                      ),
                    ),
              ],
            ),
          ),
    );
  }

  // ── PENERIMAAN SETORAN ────────────────────────────────────────────────────
  List<Widget> _buildPenerimaanSetoranSlivers(
    BuildContext context,
    MentorState state,
    List<SantriModel> santriList,
    bool isLoading,
    bool isDark,
    Color accentColor,
    AccessState access,
    String filterPeriod,
    String? filterSantriId,
    String filterType,
    void Function(String period, String? santriId, String type) onFilterChanged,
  ) {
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
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: accentColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Riwayat setoran hafalan dari santri bimbingan',
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _FilterChip(
                      label: 'Semua',
                      selected: filterPeriod == 'semua',
                      onTap:
                          () => onFilterChanged(
                            'semua',
                            filterSantriId,
                            filterType,
                          ),
                      accentColor: accentColor,
                      isDark: isDark,
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: '7 Hari',
                      selected: filterPeriod == '7hari',
                      onTap:
                          () => onFilterChanged(
                            '7hari',
                            filterSantriId,
                            filterType,
                          ),
                      accentColor: accentColor,
                      isDark: isDark,
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: '30 Hari',
                      selected: filterPeriod == '30hari',
                      onTap:
                          () => onFilterChanged(
                            '30hari',
                            filterSantriId,
                            filterType,
                          ),
                      accentColor: accentColor,
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _FilterChip(
                      label: 'Semua Santri',
                      selected:
                          filterSantriId == null || filterSantriId.isEmpty,
                      onTap:
                          () => onFilterChanged(filterPeriod, null, filterType),
                      accentColor: accentColor,
                      isDark: isDark,
                    ),
                    ...santriList.map(
                      (s) => Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: _FilterChip(
                          label: s.name.split(' ').first,
                          selected: filterSantriId == s.id,
                          onTap:
                              () => onFilterChanged(
                                filterPeriod,
                                s.id,
                                filterType,
                              ),
                          accentColor: accentColor,
                          isDark: isDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _FilterChip(
                      label: 'Semua Tipe',
                      selected: filterType == 'semua',
                      onTap:
                          () => onFilterChanged(
                            filterPeriod,
                            filterSantriId,
                            'semua',
                          ),
                      accentColor: accentColor,
                      isDark: isDark,
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Ziyadah',
                      selected: filterType == 'Ziyadah',
                      onTap:
                          () => onFilterChanged(
                            filterPeriod,
                            filterSantriId,
                            'Ziyadah',
                          ),
                      accentColor: accentColor,
                      isDark: isDark,
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Muroja\'ah',
                      selected: filterType == 'Muroja\'ah',
                      onTap:
                          () => onFilterChanged(
                            filterPeriod,
                            filterSantriId,
                            'Muroja\'ah',
                          ),
                      accentColor: accentColor,
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      if (isLoading)
        _buildLoadingSlivers(accentColor, isDark)
      else if (allSetoran.isEmpty)
        SliverToBoxAdapter(
          child: _buildEmptyState(
            Icons.inbox_outlined,
            'Belum ada setoran masuk',
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final santri = allSetoran[index]['santri'] as SantriModel;
              final log = allSetoran[index]['log'] as SetoranLog;
              final gradeColor = _gradeColor(log.grade);
              const baseDelay = 100;
              const perItemDelay = 22;
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: Duration(
                  milliseconds: baseDelay + (index * perItemDelay),
                ),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, (1 - value) * 12),
                      child: child,
                    ),
                  );
                },
                child: Padding(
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
                            color: accentColor.withOpacity(0.12),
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
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${log.surahName} · Ayat ${log.ayat}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${log.date.day}/${log.date.month}/${log.date.year}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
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
                            color: gradeColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            log.grade,
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: gradeColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }, childCount: allSetoran.length),
          ),
        ),
    ];
  }

  Widget _buildEmptyState(IconData icon, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 60),
        child: Column(
          children: [
            Icon(icon, size: 48, color: Colors.grey.withOpacity(0.4)),
            const SizedBox(height: 12),
            Text(
              message,
              style: GoogleFonts.plusJakartaSans(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Color _gradeColor(String? grade) {
    switch (grade) {
      case 'A':
        return Colors.green;
      case 'B':
        return Colors.blue;
      case 'C':
        return Colors.orange;
      case 'D':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // ── EVALUASI MINGGUAN ─────────────────────────────────────────────────────
  List<Widget> _buildEvaluasiMingguanSlivers(
    BuildContext context,
    MentorState state,
    List<SantriModel> santriList,
    bool isLoading,
    bool isDark,
    Color accentColor,
    AccessState access,
  ) {
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Evaluasi Mingguan',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: accentColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Rekap kemajuan hafalan & ibadah per minggu',
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
      if (isLoading)
        _buildLoadingSlivers(accentColor, isDark)
      else if (santriList.isEmpty)
        SliverToBoxAdapter(
          child: _buildEmptyState(
            Icons.people_outline,
            'Belum ada santri bimbingan.',
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final santri = santriList[index];
              final weekSetoran =
                  santri.history
                      .where(
                        (h) => DateTime.now().difference(h.date).inDays <= 7,
                      )
                      .length;
              final sholatScore = santri.sholatProgress;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SolariumCard(
                  margin: EdgeInsets.zero,
                  enableBlur: false,
                  useRepaintBoundary: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: accentColor.withOpacity(0.12),
                            child: Text(
                              santri.name[0],
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w700,
                                color: accentColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  santri.name,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                if (weekSetoran < 1 || sholatScore < 0.7)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.orange.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        'Perlu perhatian',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.orange.shade800,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Text(
                            '${(santri.cumulativeProgress * 100).toInt()}% Hafalan',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: accentColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _evalChip(
                            'Setoran Minggu Ini',
                            '$weekSetoran sesi',
                            Icons.history_edu,
                            accentColor,
                          ),
                          const SizedBox(width: 8),
                          _evalChip(
                            'Ketaatan Sholat',
                            '${(sholatScore * 100).toInt()}%',
                            Icons.mosque,
                            Colors.teal,
                          ),
                          const SizedBox(width: 8),
                          _evalChip(
                            'Tadarus',
                            '${(santri.tadarusProgress * 100).toInt()}%',
                            Icons.menu_book,
                            Colors.indigo,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: santri.cumulativeProgress,
                          backgroundColor:
                              isDark ? Colors.white12 : Colors.green.shade100,
                          color: accentColor,
                          minHeight: 6,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }, childCount: santriList.length),
          ),
        ),
    ];
  }

  Widget _evalChip(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: color,
                    ),
                  ),
                  Text(
                    label,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── RAPOR IBADAH ─────────────────────────────────────────────────────────
  List<Widget> _buildRaporIbadahSlivers(
    BuildContext context,
    MentorState state,
    List<SantriModel> santriList,
    bool isLoading,
    bool isDark,
    Color accentColor,
    AccessState access,
  ) {
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rapor Ibadah',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          color: accentColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Laporan ibadah & hafalan komprehensif per santri',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  if (!isLoading && santriList.isNotEmpty)
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap:
                            () => PdfGenerator.generateMentorReport(
                              santriList,
                              context,
                            ),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: accentColor.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.picture_as_pdf_rounded,
                                size: 18,
                                color: accentColor,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Ekspor PDF',
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                  color: accentColor,
                                ),
                              ),
                            ],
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
      if (isLoading)
        _buildLoadingSlivers(accentColor, isDark)
      else if (santriList.isEmpty)
        SliverToBoxAdapter(
          child: _buildEmptyState(
            Icons.people_outline,
            'Belum ada santri bimbingan.',
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final santri = santriList[index];
              final totalSetoran = santri.history.length;
              final avgGrade =
                  santri.history.isEmpty
                      ? '-'
                      : _avgGrade(
                        santri.history
                            .map((h) => h.grade)
                            .whereType<String>()
                            .toList(),
                      );
              final sholatTotal = santri.sholatRecords.fold<int>(0, (sum, r) {
                int count = 0;
                if (r.isSubuh) count++;
                if (r.isDzuhur) count++;
                if (r.isAshar) count++;
                if (r.isMaghrib) count++;
                if (r.isIsya) count++;
                return sum + count;
              });
              final sholatMax = santri.sholatRecords.length * 5;
              final sholatPct =
                  sholatMax == 0
                      ? 0
                      : ((sholatTotal / sholatMax) * 100).round();

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: SolariumCard(
                  margin: EdgeInsets.zero,
                  enableBlur: false,
                  useRepaintBoundary: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundImage:
                                santri.photoUrl.isNotEmpty
                                    ? NetworkImage(santri.photoUrl)
                                    : null,
                            backgroundColor: accentColor.withOpacity(0.12),
                            child:
                                santri.photoUrl.isEmpty
                                    ? Icon(Icons.person, color: accentColor)
                                    : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  santri.name,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  santri.progressList.isNotEmpty
                                      ? 'Target: ${santri.progressList.first.surahName}'
                                      : 'Target: -',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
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
                              color: _gradeColor(avgGrade).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Nilai: $avgGrade',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                                color: _gradeColor(avgGrade),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _raporStat(
                            'Hafalan',
                            '${(santri.cumulativeProgress * 100).toInt()}%',
                            accentColor,
                          ),
                          _raporStat(
                            'Setoran',
                            '$totalSetoran sesi',
                            Colors.blue,
                          ),
                          _raporStat('Sholat', '$sholatPct%', Colors.teal),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: santri.cumulativeProgress,
                          backgroundColor:
                              isDark ? Colors.white12 : Colors.green.shade100,
                          color: accentColor,
                          minHeight: 6,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }, childCount: santriList.length),
          ),
        ),
    ];
  }

  Widget _raporStat(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: color,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  String _avgGrade(List<String> grades) {
    if (grades.isEmpty) return '-';
    final map = {'A': 4, 'B': 3, 'C': 2, 'D': 1};
    final avg =
        grades.fold<int>(0, (s, g) => s + (map[g] ?? 0)) / grades.length;
    if (avg >= 3.5) return 'A';
    if (avg >= 2.5) return 'B';
    if (avg >= 1.5) return 'C';
    return 'D';
  }

  List<Widget> _buildDaftarBimbinganSlivers(
    BuildContext context,
    MentorState state,
    List<SantriModel> santriList,
    bool isLoading,
    bool isDark,
    Color accentColor,
    AccessState access,
  ) {
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Search + Header ─────────────────────────────────────────
              TextField(
                decoration: InputDecoration(
                  hintText: 'Cari nama atau target hafalan...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color:
                          isDark
                              ? Colors.white12
                              : Colors.white.withOpacity(0.6),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color:
                          isDark
                              ? Colors.white10
                              : Colors.white.withOpacity(0.4),
                    ),
                  ),
                  filled: true,
                  fillColor:
                      isDark
                          ? Colors.white.withOpacity(0.07)
                          : Colors.white.withOpacity(0.4),
                  hintStyle: GoogleFonts.plusJakartaSans(
                    color: isDark ? Colors.white38 : Colors.black38,
                    fontSize: 14,
                  ),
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
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: accentColor,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      if (isLoading)
        _buildLoadingSlivers(accentColor, isDark)
      else if (santriList.isEmpty)
        SliverPadding(
          padding: const EdgeInsets.only(top: 60),
          sliver: SliverToBoxAdapter(
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 48,
                    color: Colors.grey.withOpacity(0.5),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Belum ada santri bimbingan',
                    style: GoogleFonts.plusJakartaSans(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final santri = santriList[index];
              const baseDelay = 120;
              const perItemDelay = 24;
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: Duration(
                  milliseconds: baseDelay + (index * perItemDelay),
                ),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, (1 - value) * 16),
                      child: child,
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SolariumCard(
                    margin: EdgeInsets.zero,
                    padding: EdgeInsets.zero,
                    borderRadius: 20,
                    enableBlur: false,
                    useRepaintBoundary: true,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => BlocProvider.value(
                                value: context.read<MentorCubit>(),
                                child: SantriDetailPage(santri: santri),
                              ),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor:
                                    isDark
                                        ? Colors.white12
                                        : Colors.green.shade100,
                                backgroundImage:
                                    santri.photoUrl.isNotEmpty
                                        ? ResizeImage(
                                          NetworkImage(santri.photoUrl),
                                          width: 144,
                                          height: 144,
                                        )
                                        : null,
                                child:
                                    santri.photoUrl.isEmpty
                                        ? Icon(Icons.person, color: accentColor)
                                        : null,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      santri.name,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Row(
                                      children: [
                                        Text(
                                          'Target: ${santri.activeTarget}',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 13,
                                            color: Colors.grey,
                                          ),
                                        ),
                                        if (_daysSinceLastSetoranBadge(
                                              santri,
                                            ) !=
                                            null) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.orange.withOpacity(
                                                0.15,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              _daysSinceLastSetoranBadge(
                                                santri,
                                              )!,
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                    color:
                                                        Colors.orange.shade800,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ],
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
                                    backgroundColor:
                                        isDark
                                            ? Colors.white12
                                            : Colors.green.shade100,
                                    color: accentColor,
                                    minHeight: 7,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                '${(santri.cumulativeProgress * 100).toInt()}%',
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w700,
                                  color: accentColor,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {
                                    showDialog<Map<String, dynamic>>(
                                      context: context,
                                      builder:
                                          (_) => MentorProgressDialog(
                                            santri: santri,
                                          ),
                                    ).then((result) {
                                      if (result != null && context.mounted) {
                                        context
                                            .read<MentorCubit>()
                                            .updateSantriProgress(
                                              santri.id,
                                              result,
                                            );
                                        HapticFeedback.mediumImpact();
                                        SolariumToast.showSuccess(
                                          context,
                                          'Penilaian untuk ${santri.name} berhasil disimpan',
                                          fromTop: true,
                                        );
                                      }
                                    });
                                  },
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: accentColor.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.add_task_rounded,
                                      size: 20,
                                      color: accentColor,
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
                ),
              );
            }, childCount: santriList.length),
          ),
        ),
    ];
  }

  Widget _buildLoadingSlivers(Color accentColor, bool isDark) {
    return SliverList(
      delegate: SliverChildBuilderDelegate((_, __) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: SolariumCard(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.all(16),
            enableBlur: false,
            useRepaintBoundary: true,
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color:
                            isDark
                                ? Colors.white12
                                : Colors.black.withOpacity(0.05),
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
                            width: 140,
                            decoration: BoxDecoration(
                              color:
                                  isDark
                                      ? Colors.white12
                                      : Colors.black.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            height: 11,
                            width: 90,
                            decoration: BoxDecoration(
                              color:
                                  isDark
                                      ? Colors.white12
                                      : Colors.black.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  height: 7,
                  decoration: BoxDecoration(
                    color:
                        isDark
                            ? Colors.white12
                            : Colors.black.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
          ),
        );
      }, childCount: 5),
    );
  }

  int _getCurrentIndex(String menu) {
    if (menu == 'Overview') return 0;
    if (menu == 'Daftar Bimbingan' || menu == 'Penerimaan Setoran') return 1;
    if (menu == 'Evaluasi Mingguan' || menu == 'Rapor Ibadah') return 2;
    return 3;
  }

  Widget _buildBottomNav(
    bool isDark,
    Color deepGreen,
    Color accentColor,
    Function(String) onSelect,
  ) {
    return GooeyBottomNav(
      currentIndex: _getCurrentIndex(activeMenu),
      onIndexChanged: (index) {
        final menus = [
          'Overview',
          'Daftar Bimbingan',
          'Evaluasi Mingguan',
          'Settings',
        ];
        onSelect(menus[index]);
      },
      onSubMenuSelected: (index, label) => onSelect(label),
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
          label: 'Bimbingan',
          subMenu: const [
            GooeySubMenuItem(
              icon: Icons.list_alt_rounded,
              label: 'Daftar Bimbingan',
            ),
            GooeySubMenuItem(
              icon: Icons.how_to_reg_rounded,
              label: 'Penerimaan Setoran',
            ),
          ],
        ),
        GooeyNavItem(
          icon: Icons.analytics_rounded,
          selectedIcon: Icons.analytics_rounded,
          label: 'Laporan',
          subMenu: const [
            GooeySubMenuItem(
              icon: Icons.pending_actions_rounded,
              label: 'Evaluasi Mingguan',
            ),
            GooeySubMenuItem(
              icon: Icons.assessment_rounded,
              label: 'Rapor Ibadah',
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
                  color: isDark ? Colors.white : const Color(0xFF1C1917),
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

        // ── BIMBINGAN SECTION ──
        _buildExpansionMenu(
          context: context,
          isDark: isDark,
          icon: Icons.people_rounded,
          title: 'Bimbingan Santri',
          subMenus: ['Daftar Bimbingan', 'Penerimaan Setoran'],
          activeMenu: activeMenu,
          onMenuSelected: onTap,
          accentColor: accentColor,
        ),

        // ── LAPORAN SECTION ──
        _buildExpansionMenu(
          context: context,
          isDark: isDark,
          icon: Icons.analytics_rounded,
          title: 'Laporan & Evaluasi',
          subMenus: ['Evaluasi Mingguan', 'Rapor Ibadah'],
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

        _buildDrawerItem(
          isDark: isDark,
          icon: Icons.settings_rounded,
          title: 'Settings',
          isActive: activeMenu == 'Settings',
          onTap: () => onTap('Settings'),
          accentColor: accentColor,
        ),
        const SizedBox(height: 4),
        _buildDrawerItem(
          isDark: isDark,
          icon: Icons.logout_rounded,
          title: 'Log Out',
          isActive: false,
          onTap: () {
            showDialog(
              context: context,
              builder: (dCtx) => LogoutConfirmationDialog(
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
    required BuildContext context,
    required bool isDark,
    required IconData icon,
    required String title,
    required List<String> subMenus,
    required String activeMenu,
    required Function(String) onMenuSelected,
    required Color accentColor,
  }) {
    final isAnyActive = subMenus.contains(activeMenu);
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        leading: Icon(
          icon,
          color: isAnyActive
              ? accentColor
              : (isDark ? Colors.white70 : Colors.black54),
        ),
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: isAnyActive ? FontWeight.w700 : FontWeight.w500,
            color: isAnyActive
                ? (isDark ? Colors.white : const Color(0xFF1C1917))
                : (isDark ? Colors.white70 : Colors.black87),
          ),
        ),
        iconColor: isDark ? Colors.white70 : Colors.black54,
        collapsedIconColor: isDark ? Colors.white70 : Colors.black54,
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
                  color: isActive
                      ? (isDark ? Colors.white : const Color(0xFF1C1917))
                      : (isDark ? Colors.white60 : Colors.black54),
                ),
              ),
              selected: isActive,
              onTap: () => onMenuSelected(subMenu),
            );
          }).toList(),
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? accentColor.withOpacity(0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 22,
                color: isActive
                    ? accentColor
                    : (isDark ? Colors.white60 : Colors.black45),
              ),
              const SizedBox(width: 16),
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive
                      ? (isDark ? Colors.white : const Color(0xFF1C1917))
                      : (isDark ? Colors.white60 : Colors.black54),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OverviewStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isDark;

  const _OverviewStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return SolariumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(12),
      borderRadius: 16,
      enableBlur: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accentColor;
  final bool isDark;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.accentColor,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
          decoration: BoxDecoration(
            color: accentColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: accentColor.withOpacity(0.2)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: accentColor),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: accentColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color accentColor;
  final bool isDark;

  const _FilterChip({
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color:
                selected
                    ? accentColor
                    : (isDark
                        ? Colors.white12
                        : Colors.black.withOpacity(0.05)),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color:
                  selected
                      ? accentColor
                      : (isDark ? Colors.white24 : Colors.black12),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color:
                    selected
                        ? (isDark ? Colors.black : Colors.white)
                        : (isDark ? Colors.white70 : Colors.black87),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
