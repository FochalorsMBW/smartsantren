import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/theme/theme_cubit.dart';
import 'package:smartsantren/core/widgets/solarium_theme_reveal.dart';
import 'package:smartsantren/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:smartsantren/features/auth/presentation/cubit/auth_state.dart';

/// Halaman Profil & Pengaturan untuk semua role.
/// Fitur: Edit nama/foto profil, toggle Dark Mode, tombol Logout.
class ProfileSettingsPage extends StatefulWidget {
  const ProfileSettingsPage({Key? key}) : super(key: key);

  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage> {
  late TextEditingController _nameController;
  bool _notificationsEnabled = true;
  bool _biometricEnabled = false;

  // Helper to extract user info from AuthCubit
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
          return 'Admin';
        case 'mentor':
          return 'Mentor';
        default:
          return 'Santri';
      }
    }
    return 'Santri';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _nameController = TextEditingController(text: _userName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final deepGreen = const Color(0xFF1B5E20);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          // Glassmorphism App Bar
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            stretch: true,
            backgroundColor: deepGreen,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              centerTitle: true,
              title: LayoutBuilder(
                builder: (context, constraints) {
                  final double expandedHeight = 220.0;
                  final double collapsedHeight =
                      kToolbarHeight + MediaQuery.of(context).padding.top;
                  final double currentHeight = constraints.maxHeight;
                  final double opacity =
                      ((currentHeight - collapsedHeight) /
                          (expandedHeight - collapsedHeight))
                      .clamp(0.0, 1.0);

                  return AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: opacity < 0.2 ? 1.0 : 0.0,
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
              background: Stack(
                children: [
                  // ── Premium Mesh Background ──
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [deepGreen, const Color(0xFF2E7D32)],
                      ),
                    ),
                  ),
                  // Animated or Static Mesh Blobs for depth
                  Positioned(
                    top: -40,
                    right: -20,
                    child: CircleAvatar(
                      radius: 80,
                      backgroundColor: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                  // User Info Layer
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final double expandedHeight = 220.0;
                      final double collapsedHeight =
                          kToolbarHeight + MediaQuery.of(context).padding.top;
                      final double currentHeight = constraints.maxHeight;
                      final double opacity =
                          ((currentHeight - collapsedHeight) /
                              (expandedHeight - collapsedHeight))
                          .clamp(0.0, 1.0);

                      return Opacity(
                        opacity: opacity,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(height: 40),
                              Stack(
                                alignment: Alignment.bottomRight,
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white24,
                                        width: 3,
                                      ),
                                    ),
                                    child: CircleAvatar(
                                      radius: 44,
                                      backgroundColor: Colors.green.shade900,
                                      backgroundImage: NetworkImage(
                                        'https://ui-avatars.com/api/?name=${Uri.encodeComponent(_userName)}&size=200&background=1B5E20&color=fff',
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color:
                                          isDark
                                              ? Colors.greenAccent
                                              : Colors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black26,
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      Icons.camera_alt,
                                      size: 14,
                                      color: isDark ? Colors.black : deepGreen,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _userName,
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '$_userRole • SmartSantren',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.white70,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // Settings Sections
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile Edit Section
                  _buildSectionHeader(
                    'Informasi Akun',
                    theme,
                    isDark,
                    deepGreen,
                  ),
                  _buildCard(
                    theme,
                    isDark,
                    children: [
                      _buildEditableField(
                        context: context,
                        icon: Icons.person_outline,
                        label: 'Nama Lengkap',
                        value: _userName,
                        deepGreen: deepGreen,
                        isDark: isDark,
                      ),
                      const Divider(height: 1),
                      _buildEditableField(
                        context: context,
                        icon: Icons.email_outlined,
                        label: 'Email',
                        value: _userEmail,
                        deepGreen: deepGreen,
                        isDark: isDark,
                      ),
                      const Divider(height: 1),
                      _buildEditableField(
                        context: context,
                        icon: Icons.badge_outlined,
                        label: 'Role',
                        value: _userRole,
                        deepGreen: deepGreen,
                        isDark: isDark,
                        editable: false,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // App Preferences
                  _buildSectionHeader(
                    'Preferensi Aplikasi',
                    theme,
                    isDark,
                    deepGreen,
                  ),
                  _buildCard(
                    theme,
                    isDark,
                    children: [
                      SwitchListTile(
                        title: const Text('Notifikasi Push'),
                        subtitle: const Text(
                          'Terima pemberitahuan setoran & nilai',
                        ),
                        secondary: Icon(
                          Icons.notifications_outlined,
                          color: isDark ? Colors.greenAccent : deepGreen,
                        ),
                        value: _notificationsEnabled,
                        activeColor: deepGreen,
                        onChanged:
                            (val) =>
                                setState(() => _notificationsEnabled = val),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: const Text('Login Biometrik'),
                        subtitle: const Text('Gunakan Fingerprint / Face ID'),
                        secondary: Icon(
                          Icons.fingerprint,
                          color: isDark ? Colors.greenAccent : deepGreen,
                        ),
                        value: _biometricEnabled,
                        activeColor: deepGreen,
                        onChanged:
                            (val) => setState(() => _biometricEnabled = val),
                      ),
                      const Divider(height: 1),
                      // ─── iOS-style ThemePicker ─────────────────────────
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.palette_outlined,
                              color: isDark ? Colors.greenAccent : deepGreen,
                              size: 22,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Tema Aplikasi',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  BlocBuilder<ThemeCubit, ThemeState>(
                                    builder: (context, themeState) {
                                      return _buildThemePicker(
                                        context,
                                        themeState.mode,
                                        isDark,
                                        deepGreen,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Danger Zone / Account Actions
                  _buildSectionHeader('Akun', theme, isDark, deepGreen),
                  _buildCard(
                    theme,
                    isDark,
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.lock_reset,
                          color: Colors.orange,
                        ),
                        title: const Text('Ubah Password'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Fitur ubah password akan tersedia setelah integrasi Firebase.',
                              ),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.logout, color: Colors.red),
                        title: const Text(
                          'Keluar dari Aplikasi',
                          style: TextStyle(color: Colors.red),
                        ),
                        trailing: const Icon(
                          Icons.chevron_right,
                          color: Colors.red,
                        ),
                        onTap: () => _confirmLogout(context),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),
                  Center(
                    child: Text(
                      'SmartSantren v1.0.0 • © 2026',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            isDark
                                ? Colors.grey.shade500
                                : Colors.grey.shade400,
                      ),
                    ),
                  ),
                  const SizedBox(height: 80), // Bottom nav padding
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    String title,
    ThemeData theme,
    bool isDark,
    Color deepGreen,
  ) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 8.0, top: 4.0),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: isDark ? Colors.greenAccent : deepGreen,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildCard(
    ThemeData theme,
    bool isDark, {
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.shade200,
        ),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildEditableField({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
    required Color deepGreen,
    required bool isDark,
    bool editable = true,
  }) {
    return ListTile(
      leading: Icon(icon, color: isDark ? Colors.greenAccent : deepGreen),
      title: Text(
        label,
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      trailing:
          editable
              ? Icon(
                Icons.edit_outlined,
                size: 18,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade500,
              )
              : null,
      onTap:
          editable
              ? () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Edit $label akan tersedia setelah integrasi Firebase.',
                    ),
                  ),
                );
              }
              : null,
    );
  }

  /// iOS-style segmented ThemePicker using Material 3 SegmentedButton
  Widget _buildThemePicker(
    BuildContext context,
    ThemeMode current,
    bool isDark,
    Color deepGreen,
  ) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<ThemeMode>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(
            value: ThemeMode.light,
            icon: Icon(Icons.light_mode, size: 14),
            label: Text('Terang'),
          ),
          ButtonSegment(
            value: ThemeMode.dark,
            icon: Icon(Icons.dark_mode, size: 14),
            label: Text('Gelap'),
          ),
          ButtonSegment(
            value: ThemeMode.system,
            icon: Icon(Icons.smartphone, size: 14),
            label: Text('Sistem'),
          ),
        ],
        selected: {current},
        onSelectionChanged: (Set<ThemeMode> newSelection) async {
          final mode = newSelection.first;
          
          // Trigger reveal from top-right corner
          final revealState = SolariumThemeReveal.of(context);
          if (revealState != null) {
            final size = MediaQuery.of(context).size;
            await revealState.reveal(from: Offset(size.width, 0));
          }
          
          if (context.mounted) {
            context.read<ThemeCubit>().setTheme(mode);
          }
        },
        style: ButtonStyle(
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 4),
          ),
          backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
            if (states.contains(WidgetState.selected)) {
              return isDark ? Colors.greenAccent : deepGreen;
            }
            return Colors.transparent;
          }),
          foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
            if (states.contains(WidgetState.selected)) {
              return isDark ? Colors.black : Colors.white;
            }
            return isDark ? Colors.grey.shade400 : Colors.grey.shade600;
          }),
          textStyle: WidgetStatePropertyAll(
            GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text('Konfirmasi Logout'),
            content: const Text(
              'Apakah kamu yakin ingin keluar dari akun ini?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () {
                  Navigator.pop(context);
                  context.read<AuthCubit>().logout();
                },
                child: const Text('Ya, Keluar'),
              ),
            ],
          ),
    );
  }
}
