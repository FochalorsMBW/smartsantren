import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/theme/app_colors.dart';
import 'package:smartsantren/core/widgets/solarium_background.dart';
import 'package:smartsantren/core/widgets/solarium_toast.dart';
import 'package:smartsantren/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:smartsantren/features/auth/presentation/cubit/auth_state.dart';
import 'package:smartsantren/core/theme/app_theme.dart';
import 'package:smartsantren/core/widgets/solarium_avatar.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';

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

  IconData get _roleIcon {
    final state = context.read<AuthCubit>().state;
    if (state is Authenticated) {
      switch (state.user.role.name) {
        case 'admin':
          return Icons.admin_panel_settings_rounded;
        case 'mentor':
          return Icons.school_rounded;
        default:
          return Icons.person_rounded;
      }
    }
    return Icons.person_rounded;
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
    final currentYear = DateTime.now().year;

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
                icon: Icon(
                  Icons.arrow_back_rounded,
                  color: isDark ? Colors.white : AppTheme.charcoal,
                ),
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
                            colors:
                                isDark
                                    ? [AppTheme.charcoal, AppTheme.slateDark]
                                    : [
                                      const Color(0xFFF0FDF4),
                                      const Color(0xFFECFDF5),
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
                              kToolbarHeight +
                              MediaQuery.of(context).padding.top;
                          final currentHeight = constraints.maxHeight;
                          final collapseRatio = ((currentHeight -
                                      collapsedHeight) /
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
                                            Colors.white.withValues(
                                              alpha: 0.15,
                                            ),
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
                                        accentColor: accent,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      _userName,
                                      style: GoogleFonts.plusJakartaSans(
                                        color:
                                            isDark
                                                ? Colors.white
                                                : AppTheme.charcoal,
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
                                          Icon(
                                            _roleIcon,
                                            size: 14,
                                            color:
                                                isDark
                                                    ? Colors.white70
                                                    : AppTheme.charcoal
                                                        .withValues(
                                                          alpha: 0.72,
                                                        ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            _userRole,
                                            style: GoogleFonts.plusJakartaSans(
                                              color:
                                                  isDark
                                                      ? Colors.white70
                                                      : AppTheme.charcoal
                                                          .withValues(
                                                            alpha: 0.7,
                                                          ),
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
                    child: Opacity(opacity: _bodyFade.value, child: child),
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
                        children: [
                          _infoTile(
                            icon: Icons.person_outline_rounded,
                            label: 'Nama Lengkap',
                            value: _userName,
                            accent: accent,
                            isDark: isDark,
                            onTap:
                                () => _showEditNameDialog(
                                  context,
                                  accent,
                                  isDark,
                                ),
                          ),
                          _divider(isDark),
                          _infoTile(
                            icon: Icons.email_outlined,
                            label: 'Email',
                            value: _userEmail,
                            accent: accent,
                            isDark: isDark,
                            editable: false,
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

                      // Account Actions
                      _sectionLabel('AKUN', isDark),
                      _settingsGroup(
                        children: [
                          _actionTile(
                            icon: Icons.lock_reset_rounded,
                            label: 'Ubah Password',
                            iconColor: Colors.orange,
                            isDark: isDark,
                            onTap:
                                () => _showEditPasswordDialog(
                                  context,
                                  accent,
                                  isDark,
                                ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 40),
                      Center(
                        child: Column(
                          children: [
                            Text(
                              'SmartSantren',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color:
                                    isDark
                                        ? Colors.grey.shade600
                                        : Colors.grey.shade400,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Version 2.0.0',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color:
                                    isDark
                                        ? Colors.grey.shade700
                                        : Colors.grey.shade400,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '\u00A9 $currentYear SmartSantren - All Rights Reserved',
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
      ),
    );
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
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  Widget _settingsGroup({required List<Widget> children}) {
    return SolariumCard(
      glassVariant: SolariumGlassVariant.panel,
      enableBlur: false,
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      borderRadius: 16,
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

  void _showEditNameDialog(BuildContext context, Color accent, bool isDark) {
    final controller = TextEditingController(text: _userName);
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SolariumCard(
              padding: const EdgeInsets.all(24),
              enableBlur: true,
              blurSigma: 18,
              glassVariant: SolariumGlassVariant.modal,
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Ubah Nama Lengkap',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: controller,
                      style: GoogleFonts.plusJakartaSans(fontSize: 14),
                      decoration: InputDecoration(
                        labelText: 'Nama Lengkap',
                        filled: true,
                        fillColor: AppColors.surfaceControl(isDark),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Nama tidak boleh kosong';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            'Batal',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white70 : Colors.black54,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accent,
                            foregroundColor:
                                Theme.of(context).colorScheme.onPrimary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            if (formKey.currentState?.validate() ?? false) {
                              context.read<AuthCubit>().updateProfile(
                                name: controller.text,
                              );
                              Navigator.pop(context);
                              SolariumToast.showSuccess(
                                context,
                                'Nama berhasil diperbarui!',
                              );
                            }
                          },
                          child: Text(
                            'Simpan',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w700,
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
      },
    );
  }

  void _showEditPasswordDialog(
    BuildContext context,
    Color accent,
    bool isDark,
  ) {
    final currentPasswordController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SolariumCard(
              padding: const EdgeInsets.all(24),
              enableBlur: true,
              blurSigma: 18,
              glassVariant: SolariumGlassVariant.modal,
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Ubah Password',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: currentPasswordController,
                      obscureText: true,
                      style: GoogleFonts.plusJakartaSans(fontSize: 14),
                      decoration: InputDecoration(
                        labelText: 'Password Saat Ini',
                        filled: true,
                        fillColor: AppColors.surfaceControl(isDark),
                      ),
                      validator:
                          (value) =>
                              value == null || value.isEmpty
                                  ? 'Password saat ini wajib diisi'
                                  : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: passwordController,
                      obscureText: true,
                      style: GoogleFonts.plusJakartaSans(fontSize: 14),
                      decoration: InputDecoration(
                        labelText: 'Password Baru',
                        filled: true,
                        fillColor: AppColors.surfaceControl(isDark),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Password baru wajib diisi';
                        }
                        if (v.length < 12) {
                          return 'Password minimal 12 karakter';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: confirmPasswordController,
                      obscureText: true,
                      style: GoogleFonts.plusJakartaSans(fontSize: 14),
                      decoration: InputDecoration(
                        labelText: 'Konfirmasi Password Baru',
                        filled: true,
                        fillColor: AppColors.surfaceControl(isDark),
                      ),
                      validator: (v) {
                        if (v != passwordController.text) {
                          return 'Konfirmasi password tidak cocok';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            'Batal',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white70 : Colors.black54,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accent,
                            foregroundColor:
                                Theme.of(context).colorScheme.onPrimary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            if (formKey.currentState?.validate() ?? false) {
                              final success = await context
                                  .read<AuthCubit>()
                                  .changePassword(
                                    currentPassword:
                                        currentPasswordController.text,
                                    newPassword: passwordController.text,
                                  );
                              if (!context.mounted) return;
                              if (!success) {
                                SolariumToast.showError(
                                  context,
                                  'Password gagal diperbarui.',
                                );
                                return;
                              }
                              Navigator.pop(context);
                              SolariumToast.showSuccess(
                                context,
                                'Password berhasil diperbarui!',
                              );
                            }
                          },
                          child: Text(
                            'Simpan',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w700,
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
      },
    );
  }

  Widget _infoTile({
    required IconData icon,
    required String label,
    required String value,
    required Color accent,
    required bool isDark,
    bool editable = true,
    VoidCallback? onTap,
  }) {
    return ListTile(
      onTap: editable ? onTap : null,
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
      trailing:
          editable
              ? Icon(
                Icons.edit_outlined,
                size: 16,
                color: isDark ? Colors.white24 : Colors.grey.shade400,
              )
              : null,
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
}
