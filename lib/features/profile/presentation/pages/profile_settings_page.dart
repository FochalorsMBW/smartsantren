import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/theme/theme_cubit.dart';
import 'package:smartsantren/core/widgets/solarium_background.dart';
import 'package:smartsantren/core/widgets/solarium_theme_reveal.dart';
import 'package:smartsantren/core/widgets/solarium_toast.dart';
import 'package:smartsantren/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:smartsantren/features/auth/presentation/cubit/auth_state.dart';
import 'package:smartsantren/core/theme/app_theme.dart';
import 'package:smartsantren/core/widgets/solarium_avatar.dart';
/// Halaman Profil & Pengaturan V2 — Premium settings page with
/// parallax header, grouped setting cards, animated toggle,
/// and polished typography.
class ProfileSettingsPage extends StatefulWidget {
  const ProfileSettingsPage({super.key});

  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage>
    with SingleTickerProviderStateMixin {
  bool _notificationsEnabled = true;
  bool _biometricEnabled = false;

  late AnimationController _entranceController;
  late Animation<double> _headerFade;
  late Animation<double> _bodyFade;
  late Animation<Offset> _bodySlide;

  String get _userName {
    final state = context.read<AuthCubit>().state;
    if (state is Authenticated) return state.user.name;
    return 'Pengguna';
  }

  String get _userEmail {
    final state = context.read<AuthCubit>().state;
    if (state is Authenticated) return state.user.email ?? '-';
    return '-';
  }

  String get _userRole {
    final state = context.read<AuthCubit>().state;
    if (state is Authenticated) {
      switch (state.user.role.name) {
        case 'admin':
          return 'Administrator';
        case 'mentor':
          return 'Mentor';
        default:
          return 'Santri';
      }
    }
    return 'Santri';
  }

  String get _roleIcon {
    final state = context.read<AuthCubit>().state;
    if (state is Authenticated) {
      switch (state.user.role.name) {
        case 'admin':
          return '🛡️';
        case 'mentor':
          return '📚';
        default:
          return '🕌';
      }
    }
    return '🕌';
  }

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _headerFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    _bodyFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.2, 0.7, curve: Curves.easeOut),
      ),
    );

    _bodySlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.2, 0.7, curve: Curves.easeOutCubic),
      ),
    );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SolariumBackground(
        child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ─── Premium Header ─────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            stretch: true,
            backgroundColor: isDark ? AppTheme.charcoal : AppTheme.iceWhite,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_rounded,
                  color: isDark ? Colors.white : AppTheme.charcoal),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              centerTitle: true,
              title: LayoutBuilder(
                builder: (context, constraints) {
                  final expandedHeight = 240.0;
                  final collapsedHeight =
                      kToolbarHeight + MediaQuery.of(context).padding.top;
                  final currentHeight = constraints.maxHeight;
                  final collapseRatio = ((currentHeight - collapsedHeight) /
                          (expandedHeight - collapsedHeight))
                      .clamp(0.0, 1.0);

                  return AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: collapseRatio < 0.2 ? 1.0 : 0.0,
                    child: Text(
                      'Profil',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        color: Colors.white,
                      ),
                    ),
                  );
                },
              ),
              background: AnimatedBuilder(
                animation: _headerFade,
                builder: (context, child) {
                  return Opacity(opacity: _headerFade.value, child: child);
                },
                child: Stack(
                  children: [
                    // Gradient background
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isDark
                              ? [AppTheme.charcoal, AppTheme.slateDark]
                              : [
                                  const Color(0xFFF0FDF4),
                                  const Color(0xFFECFDF5)
                                ],
                        ),
                      ),
                    ),
                    // Decorative elements
                    Positioned(
                      top: -50,
                      right: -30,
                      child: Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0.08),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -30,
                      left: -20,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0.05),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                    // User info with parallax
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final expandedHeight = 240.0;
                        final collapsedHeight =
                            kToolbarHeight + MediaQuery.of(context).padding.top;
                        final currentHeight = constraints.maxHeight;
                        final collapseRatio =
                            ((currentHeight - collapsedHeight) /
                                    (expandedHeight - collapsedHeight))
                                .clamp(0.0, 1.0);

                        return Opacity(
                          opacity: collapseRatio,
                          child: Transform.translate(
                            offset: Offset(0, (1 - collapseRatio) * -20),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(height: 40),
                                  // Avatar with gradient ring
                                  Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.white.withValues(alpha: 0.6),
                                          Colors.white.withValues(alpha: 0.15),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                    ),
                                    child: SolariumAvatar(
                                      size: 88,
                                      name: _userName,
                                      photoUrl:
                                          'https://ui-avatars.com/api/?name=${Uri.encodeComponent(_userName)}&size=200&background=1B5E20&color=fff',
                                      isDark: isDark,
                                      accentColor: AppTheme.deepGreen,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    _userName,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: isDark ? Colors.white : AppTheme.charcoal,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: accent.withValues(alpha: 0.1),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          _roleIcon,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          _userRole,
                                          style: GoogleFonts.plusJakartaSans(
                                            color: isDark ? Colors.white70 : AppTheme.charcoal.withValues(alpha: 0.7),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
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

          // ─── Settings Body ──────────────────────────────────────────
          SliverToBoxAdapter(
            child: AnimatedBuilder(
              animation: _entranceController,
              builder: (context, child) {
                return SlideTransition(
                  position: _bodySlide,
                  child: Opacity(
                    opacity: _bodyFade.value,
                    child: child,
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Account Info
                    _sectionLabel('INFORMASI AKUN', isDark),
                    _settingsGroup(
                      isDark: isDark,
                      children: [
                        _infoTile(
                          icon: Icons.person_outline_rounded,
                          label: 'Nama Lengkap',
                          value: _userName,
                          accent: accent,
                          isDark: isDark,
                        ),
                        _divider(isDark),
                        _infoTile(
                          icon: Icons.email_outlined,
                          label: 'Email',
                          value: _userEmail,
                          accent: accent,
                          isDark: isDark,
                        ),
                        _divider(isDark),
                        _infoTile(
                          icon: Icons.badge_outlined,
                          label: 'Role',
                          value: _userRole,
                          accent: accent,
                          isDark: isDark,
                          editable: false,
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // App Preferences
                    _sectionLabel('PREFERENSI', isDark),
                    _settingsGroup(
                      isDark: isDark,
                      children: [
                        _toggleTile(
                          icon: Icons.notifications_outlined,
                          label: 'Notifikasi Push',
                          subtitle: 'Terima pemberitahuan setoran & nilai',
                          value: _notificationsEnabled,
                          accent: accent,
                          isDark: isDark,
                          onChanged: (val) =>
                              setState(() => _notificationsEnabled = val),
                        ),
                        _divider(isDark),
                        _toggleTile(
                          icon: Icons.fingerprint_rounded,
                          label: 'Login Biometrik',
                          subtitle: 'Gunakan Fingerprint / Face ID',
                          value: _biometricEnabled,
                          accent: accent,
                          isDark: isDark,
                          onChanged: (val) =>
                              setState(() => _biometricEnabled = val),
                        ),
                        _divider(isDark),
                        _themePicker(isDark, accent),
                        _divider(isDark),
                        _accentColorPicker(isDark, accent),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Account Actions
                    _sectionLabel('AKUN', isDark),
                    _settingsGroup(
                      isDark: isDark,
                      children: [
                        _actionTile(
                          icon: Icons.lock_reset_rounded,
                          label: 'Ubah Password',
                          iconColor: Colors.orange,
                          isDark: isDark,
                          onTap: () {
                            AppPopup.info(
                              context,
                              'Fitur ubah password akan tersedia segera.',
                            );
                          },
                        ),
                        _divider(isDark),
                        _actionTile(
                          icon: Icons.logout_rounded,
                          label: 'Keluar dari Aplikasi',
                          iconColor: Colors.red,
                          textColor: Colors.red,
                          isDark: isDark,
                          onTap: () => _confirmLogout(context),
                        ),
                      ],
                    ),

                    const SizedBox(height: 40),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            'SmartSantren Admin Dashboard',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? Colors.grey.shade600
                                  : Colors.grey.shade400,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Version 2.0.0 • Polished Edition',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: isDark
                                  ? Colors.grey.shade700
                                  : Colors.grey.shade400,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '© 2024 SmartSantren — All Rights Reserved',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              color: isDark ? Colors.white24 : Colors.black12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ));
  }

  // ─── Building Blocks ────────────────────────────────────────────────────

  Widget _sectionLabel(String text, bool isDark) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10, top: 4),
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: isDark
              ? theme.colorScheme.primary
              : AppTheme.deepGreen,
        ),
      ),
    );
  }

  Widget _settingsGroup({
    required bool isDark,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.slateDark.withValues(alpha: 0.5) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.shade200,
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(children: children),
    );
  }

  Widget _divider(bool isDark) {
    return Divider(
      height: 1,
      thickness: 0.5,
      indent: 56,
      color: isDark ? Colors.white10 : Colors.grey.shade200,
    );
  }

  Widget _infoTile({
    required IconData icon,
    required String label,
    required String value,
    required Color accent,
    required bool isDark,
    bool editable = true,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: accent.withValues(alpha: isDark ? 0.15 : 0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: accent),
      ),
      title: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: isDark ? Colors.white38 : Colors.grey.shade500,
        ),
      ),
      subtitle: Text(
        value,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white : AppTheme.charcoal,
        ),
      ),
      trailing: editable
          ? Icon(
              Icons.edit_outlined,
              size: 16,
              color: isDark ? Colors.white24 : Colors.grey.shade400,
            )
          : null,
    );
  }

  Widget _toggleTile({
    required IconData icon,
    required String label,
    required String subtitle,
    required bool value,
    required Color accent,
    required bool isDark,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      secondary: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: accent.withValues(alpha: isDark ? 0.15 : 0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: accent),
      ),
      title: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          color: isDark ? Colors.white38 : Colors.grey.shade500,
        ),
      ),
      value: value,
      activeColor: accent,
      onChanged: (val) {
        HapticFeedback.selectionClick();
        onChanged(val);
      },
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String label,
    required Color iconColor,
    required bool isDark,
    required VoidCallback onTap,
    Color? textColor,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: iconColor),
      ),
      title: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: textColor ?? (isDark ? Colors.white24 : Colors.grey.shade400),
      ),
      onTap: onTap,
    );
  }

  Widget _themePicker(bool isDark, Color accent) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: isDark ? 0.15 : 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.palette_outlined, size: 18, color: accent),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tema Aplikasi',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                BlocBuilder<ThemeCubit, ThemeState>(
                  builder: (context, themeState) {
                    return _buildThemeSegment(
                      context,
                      themeState.mode,
                      isDark,
                      accent,
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeSegment(
    BuildContext context,
    ThemeMode current,
    bool isDark,
    Color accent,
  ) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<ThemeMode>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(
            value: ThemeMode.light,
            icon: Icon(Icons.light_mode_rounded, size: 14),
            label: Text('Terang'),
          ),
          ButtonSegment(
            value: ThemeMode.dark,
            icon: Icon(Icons.dark_mode_rounded, size: 14),
            label: Text('Gelap'),
          ),
          ButtonSegment(
            value: ThemeMode.system,
            icon: Icon(Icons.smartphone_rounded, size: 14),
            label: Text('Sistem'),
          ),
        ],
        selected: {current},
        onSelectionChanged: (Set<ThemeMode> newSelection) async {
          HapticFeedback.selectionClick();
          final mode = newSelection.first;

          final revealState = SolariumThemeReveal.of(context);
          if (revealState != null) {
            final size = MediaQuery.of(context).size;
            await revealState.reveal(from: Offset(size.width, 0));
          }

          if (context.mounted) {
            context.read<ThemeCubit>().setTheme(mode);
          }
        },
      ),
    );
  }

  Widget _accentColorPicker(bool isDark, Color accent) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: isDark ? 0.15 : 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.colorize_rounded, size: 18, color: accent),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Warna Aksen',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                BlocBuilder<ThemeCubit, ThemeState>(
                  builder: (context, themeState) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: ThemeCubit.presets.map((color) {
                        final isSelected = themeState.accentColor.value == color.value;
                        return GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            context.read<ThemeCubit>().setAccentColor(color);
                          },
                          child: AnimatedContainer(
                            duration: AppTheme.durationNormal,
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? color : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  if (isSelected)
                                    BoxShadow(
                                      color: color.withValues(alpha: 0.4),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                ],
                              ),
                              child: isSelected
                                  ? const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 14,
                                    )
                                  : null,
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    AppPopup.destructive(
      context,
      title: 'Konfirmasi Logout',
      content: 'Apakah kamu yakin ingin keluar dari akun ini?',
      onConfirm: () => context.read<AuthCubit>().logout(),
    );
  }
}
