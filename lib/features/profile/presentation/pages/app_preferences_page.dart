import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:smartsantren/core/settings/settings_cubit.dart';
import 'package:smartsantren/core/theme/app_colors.dart';
import 'package:smartsantren/core/theme/theme_cubit.dart';
import 'package:smartsantren/core/widgets/solarium_background.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';
import 'package:smartsantren/core/widgets/solarium_route.dart';
import 'package:smartsantren/core/widgets/solarium_theme_reveal.dart';
import 'package:smartsantren/core/widgets/solarium_toast.dart';

class AppPreferencesPage extends StatelessWidget {
  const AppPreferencesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'Preferensi Aplikasi',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary(isDark),
        elevation: 0,
        centerTitle: true,
      ),
      body: const SolariumBackground(
        child: SafeArea(child: AppPreferencesPanel()),
      ),
    );
  }
}

class AppPreferencesPanel extends StatelessWidget {
  const AppPreferencesPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = Theme.of(context).colorScheme.primary;

    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, settingsState) {
        return ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          children: [
            _SectionHeader(title: 'TAMPILAN', isDark: isDark),
            _SettingsGroup(
              children: [
                _ThemePicker(isDark: isDark, accent: accent),
                _Divider(isDark: isDark),
                _AccentColorPicker(isDark: isDark, accent: accent),
                _Divider(isDark: isDark),
                _FontSizePicker(isDark: isDark, accent: accent),
              ],
            ),
            const SizedBox(height: 24),
            _SectionHeader(title: 'NOTIFIKASI', isDark: isDark),
            _SettingsGroup(
              children: [
                _SwitchTile(
                  icon: Icons.notifications_none_rounded,
                  title: 'Notifikasi Aktivitas',
                  subtitle: 'Tampilkan aktivitas penting di dalam aplikasi',
                  value: settingsState.notificationsEnabled,
                  accent: accent,
                  onChanged:
                      (value) => context
                          .read<SettingsCubit>()
                          .toggleNotifications(value),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _SectionHeader(title: 'KEAMANAN MASUK', isDark: isDark),
            _SettingsGroup(
              children: [
                _InfoTile(
                  icon: Icons.fingerprint_rounded,
                  title: 'Login Biometrik',
                  subtitle: 'Fingerprint dan Face ID belum tersedia',
                  trailing: _StatusPill(
                    label: 'Segera hadir',
                    accent: accent,
                    isDark: isDark,
                  ),
                  accent: accent,
                  isDark: isDark,
                ),
              ],
            ),
            const SizedBox(height: 24),
            _SectionHeader(title: 'UMUM', isDark: isDark),
            _SettingsGroup(
              children: [
                _ActionTile(
                  icon: Icons.language_rounded,
                  title: 'Bahasa',
                  subtitle: settingsState.language,
                  accent: accent,
                  isDark: isDark,
                  onTap:
                      () => _showLanguageSheet(
                        context,
                        settingsState.language,
                        isDark,
                        accent,
                      ),
                ),
                _Divider(isDark: isDark),
                _ActionTile(
                  icon: Icons.help_outline_rounded,
                  title: 'Pusat Bantuan',
                  subtitle: 'Panduan penggunaan SmartSantren',
                  accent: accent,
                  isDark: isDark,
                  onTap:
                      () => pushSolariumPage(
                        context,
                        const AppPreferencesStaticInfoPage(
                          title: 'Pusat Bantuan',
                          items: [
                            'Akun santri dibuat dan dikelola oleh admin atau mentor.',
                            'Mentor dapat mencatat setoran dan melihat daftar bimbingan sesuai izin akses.',
                            'Admin mengelola direktori, pembagian binaan, rekap ibadah, dan pengaturan sistem.',
                            'Hubungi administrator pondok untuk reset password atau perubahan akses.',
                          ],
                        ),
                      ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _SectionHeader(title: 'TENTANG APLIKASI', isDark: isDark),
            SolariumCard(
              glassVariant: SolariumGlassVariant.panel,
              enableBlur: false,
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.all(16),
              borderRadius: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.info_outline_rounded, color: accent),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SmartSantren v2.1.5',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: AppColors.textPrimary(isDark),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Dibuat untuk modernisasi pesantren',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: AppColors.textTertiary(isDark),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Divider(color: AppColors.divider(isDark), height: 1),
                  const SizedBox(height: 16),
                  Text(
                    'Terbaru: optimasi dashboard, navigasi Solarium, dan filter setoran.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: AppColors.textSecondary(isDark),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap:
                        () => pushSolariumPage(
                          context,
                          const AppPreferencesStaticInfoPage(
                            title: 'Changelog SmartSantren',
                            items: [
                              'Controlled liquid glass untuk dashboard, form, dan navigasi.',
                              'Akses santri langsung diarsipkan mengikuti kebijakan zero gadget.',
                              'Direktori santri dan mentor memakai arsitektur paged directory.',
                              'Monitoring binaan dan rekap ibadah dibuat lebih netral dan operasional.',
                              'Notifikasi Aktivitas memakai inbox lokal dari aksi nyata aplikasi.',
                            ],
                          ),
                        ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        'Lihat Changelog Penuh',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  void _showLanguageSheet(
    BuildContext context,
    String selected,
    bool isDark,
    Color accent,
  ) {
    AppPopup.sheet(
      context,
      builder:
          (sheetContext) => SafeArea(
            top: false,
            child: SolariumCard(
              glassVariant: SolariumGlassVariant.modal,
              enableBlur: true,
              blurSigma: 18,
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              borderRadius: 28,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.textCaption(isDark),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Pilih Bahasa',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: AppColors.textPrimary(isDark),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _LanguageItem(
                    name: 'Bahasa Indonesia',
                    selected: selected,
                    accent: accent,
                  ),
                  _LanguageItem(
                    name: 'English',
                    selected: selected,
                    accent: accent,
                  ),
                  _LanguageItem(
                    name: 'Arabic',
                    selected: selected,
                    accent: accent,
                  ),
                ],
              ),
            ),
          ),
    );
  }
}

class AppPreferencesStaticInfoPage extends StatelessWidget {
  const AppPreferencesStaticInfoPage({
    super.key,
    required this.title,
    required this.items,
  });

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = Theme.of(context).colorScheme.primary;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary(isDark),
        elevation: 0,
      ),
      body: SolariumBackground(
        child: SafeArea(
          child: ListView.separated(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return SolariumCard(
                glassVariant: SolariumGlassVariant.panel,
                enableBlur: false,
                margin: EdgeInsets.zero,
                padding: const EdgeInsets.all(16),
                borderRadius: 18,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${index + 1}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        items[index],
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          height: 1.45,
                          color: AppColors.textPrimary(isDark),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.isDark});

  final String title;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: isDark ? Colors.white54 : Colors.black45,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SolariumCard(
      glassVariant: SolariumGlassVariant.panel,
      enableBlur: false,
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      borderRadius: 18,
      child: Column(children: children),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 0.5,
      indent: 56,
      color: AppColors.divider(isDark),
    );
  }
}

class _ThemePicker extends StatelessWidget {
  const _ThemePicker({required this.isDark, required this.accent});

  final bool isDark;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          _IconBox(icon: Icons.palette_outlined, color: accent, isDark: isDark),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _TileTitle('Tema Aplikasi', isDark: isDark),
                const SizedBox(height: 10),
                BlocBuilder<ThemeCubit, ThemeState>(
                  builder: (context, themeState) {
                    return SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text('Terang'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text('Gelap'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text('Sistem'),
                          ),
                        ],
                        selected: {themeState.mode},
                        onSelectionChanged: (selection) async {
                          HapticFeedback.selectionClick();
                          final mode = selection.first;
                          final revealState = SolariumThemeReveal.of(context);
                          if (revealState != null) {
                            final size = MediaQuery.sizeOf(context);
                            await revealState.reveal(
                              from: Offset(size.width, 0),
                            );
                          }
                          if (context.mounted) {
                            context.read<ThemeCubit>().setTheme(mode);
                          }
                        },
                      ),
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
}

class _AccentColorPicker extends StatelessWidget {
  const _AccentColorPicker({required this.isDark, required this.accent});

  final bool isDark;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _IconBox(
                icon: Icons.colorize_rounded,
                color: accent,
                isDark: isDark,
              ),
              const SizedBox(width: 16),
              _TileTitle('Warna Aksen', isDark: isDark),
            ],
          ),
          const SizedBox(height: 16),
          BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, themeState) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children:
                      ThemeCubit.presets.map((preset) {
                        final isSelected =
                            themeState.accentColor.toARGB32() ==
                            preset.color.toARGB32();
                        return GestureDetector(
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            context.read<ThemeCubit>().setAccentColor(
                              preset.color,
                            );
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.only(right: 12),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  isSelected
                                      ? preset.color.withValues(alpha: 0.12)
                                      : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color:
                                    isSelected
                                        ? preset.color.withValues(alpha: 0.3)
                                        : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: preset.color,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: isSelected ? 2 : 0,
                                    ),
                                    boxShadow: [
                                      if (isSelected)
                                        BoxShadow(
                                          color: preset.color.withValues(
                                            alpha: 0.4,
                                          ),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                    ],
                                  ),
                                  child:
                                      isSelected
                                          ? const Icon(
                                            Icons.check,
                                            color: Colors.white,
                                            size: 12,
                                          )
                                          : null,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  preset.name,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight:
                                        isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                    color:
                                        isSelected
                                            ? AppColors.textPrimary(isDark)
                                            : AppColors.textTertiary(isDark),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FontSizePicker extends StatelessWidget {
  const _FontSizePicker({required this.isDark, required this.accent});

  final bool isDark;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          _IconBox(
            icon: Icons.format_size_rounded,
            color: accent,
            isDark: isDark,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: BlocBuilder<SettingsCubit, SettingsState>(
              builder: (context, state) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _TileTitle('Ukuran Font', isDark: isDark),
                        Text(
                          '${state.fontSize.toInt()}pt',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Slider(
                      value: state.fontSize,
                      min: 12,
                      max: 24,
                      divisions: 6,
                      activeColor: accent,
                      inactiveColor: accent.withValues(alpha: 0.1),
                      onChanged: (value) {
                        HapticFeedback.selectionClick();
                        context.read<SettingsCubit>().setFontSize(value);
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.accent,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final Color accent;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      secondary: _IconBox(icon: icon, color: accent, isDark: isDark),
      title: _TileTitle(title, isDark: isDark),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          color: AppColors.textTertiary(isDark),
        ),
      ),
      value: value,
      activeThumbColor: accent,
      activeTrackColor: accent.withValues(alpha: 0.35),
      onChanged: (next) {
        HapticFeedback.selectionClick();
        onChanged(next);
      },
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.isDark,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: _IconBox(icon: icon, color: accent, isDark: isDark),
      title: _TileTitle(title, isDark: isDark),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          color: AppColors.textTertiary(isDark),
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textTertiary(isDark),
      ),
      onTap: onTap,
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.accent,
    required this.isDark,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final Color accent;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: _IconBox(icon: icon, color: accent, isDark: isDark),
      title: _TileTitle(title, isDark: isDark),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          color: AppColors.textTertiary(isDark),
        ),
      ),
      trailing: trailing,
    );
  }
}

class _LanguageItem extends StatelessWidget {
  const _LanguageItem({
    required this.name,
    required this.selected,
    required this.accent,
  });

  final String name;
  final String selected;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final isSelected = selected == name;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListTile(
      title: Text(
        name,
        style: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: AppColors.textPrimary(isDark),
        ),
      ),
      trailing:
          isSelected ? Icon(Icons.check_circle_rounded, color: accent) : null,
      onTap: () {
        context.read<SettingsCubit>().setLanguage(name);
        Navigator.pop(context);
        AppPopup.info(context, 'Bahasa diubah ke $name');
      },
    );
  }
}

class _IconBox extends StatelessWidget {
  const _IconBox({
    required this.icon,
    required this.color,
    required this.isDark,
  });

  final IconData icon;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.15 : 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 18, color: color),
    );
  }
}

class _TileTitle extends StatelessWidget {
  const _TileTitle(this.text, {required this.isDark});

  final String text;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary(isDark),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.accent,
    required this.isDark,
  });

  final String label;
  final Color accent;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isDark ? 0.16 : 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: accent.withValues(alpha: 0.18)),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: accent,
        ),
      ),
    );
  }
}
