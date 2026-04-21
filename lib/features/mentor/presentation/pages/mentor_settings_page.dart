import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/settings/settings_cubit.dart';
import 'package:smartsantren/core/theme/theme_cubit.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';
import 'package:smartsantren/core/widgets/solarium_background.dart';
import 'package:smartsantren/core/widgets/solarium_theme_reveal.dart';
import 'package:smartsantren/core/widgets/solarium_toast.dart';

class MentorSettingsPage extends StatelessWidget {
  const MentorSettingsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'Pengaturan',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SolariumBackground(
        child: SafeArea(
          child: MentorSettingsPanel(),
        ),
      ),
    );
  }
}

/// Isi pengaturan mentor — dipakai di [MentorSettingsPage] dan dashboard tersemat.
class MentorSettingsPanel extends StatefulWidget {
  const MentorSettingsPanel({super.key});

  @override
  State<MentorSettingsPanel> createState() => _MentorSettingsPanelState();
}

class _MentorSettingsPanelState extends State<MentorSettingsPanel> {
  bool _quietHoursEnabled = false;
  bool _biometricsEnabled = false;
  TimeOfDay _quietStart = const TimeOfDay(hour: 22, minute: 0);
  TimeOfDay _quietEnd = const TimeOfDay(hour: 4, minute: 0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const accentColor = Color(0xFF1B5E20);

    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, settingsState) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          children: [
            _sectionHeader('Tampilan', isDark),
            SolariumCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(
                      isDark
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      color: accentColor,
                    ),
                    title: Text(
                      'Mode Gelap',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    trailing: Switch.adaptive(
                      value: isDark,
                      onChanged: (val) {
                        final reveal = SolariumThemeReveal.of(context);
                        if (reveal != null) {
                          reveal.reveal(from: Offset.zero).then((_) {
                            if (!context.mounted) return;
                            context.read<ThemeCubit>().setTheme(
                                  val ? ThemeMode.dark : ThemeMode.light,
                                );
                          });
                        } else {
                          context.read<ThemeCubit>().setTheme(
                                val ? ThemeMode.dark : ThemeMode.light,
                              );
                        }
                      },
                    ),
                  ),
                  const Divider(height: 1, indent: 56),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.format_size_rounded,
                            color: accentColor, size: 20),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ukuran Font',
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              Slider(
                                value: settingsState.fontSize,
                                min: 12,
                                max: 24,
                                divisions: 6,
                                activeColor: accentColor,
                                onChanged: (val) => context
                                    .read<SettingsCubit>()
                                    .setFontSize(val),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${settingsState.fontSize.toInt()}pt',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: accentColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _sectionHeader('Notifikasi', isDark),
            SolariumCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _buildSwitchTile(
                    icon: Icons.notifications_none_rounded,
                    title: 'Notifikasi Push',
                    value: settingsState.notificationsEnabled,
                    onChanged: (v) =>
                        context.read<SettingsCubit>().toggleNotifications(v),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildSwitchTile(
                    icon: Icons.do_not_disturb_on_rounded,
                    title: 'Jangan Ganggu',
                    value: _quietHoursEnabled,
                    onChanged: (v) => setState(() => _quietHoursEnabled = v),
                  ),
                  if (_quietHoursEnabled)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(56, 0, 16, 12),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: Row(
                          children: [
                            _timeButton('Mulai', _quietStart,
                                (t) => setState(() => _quietStart = t!)),
                            const SizedBox(width: 12),
                            _timeButton('Hingga', _quietEnd,
                                (t) => setState(() => _quietEnd = t!)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _sectionHeader('Keamanan', isDark),
            SolariumCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _buildSwitchTile(
                    icon: Icons.fingerprint_rounded,
                    title: 'Login Biometrik',
                    value: _biometricsEnabled,
                    onChanged: (v) => setState(() => _biometricsEnabled = v),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.lock_outline_rounded,
                        color: accentColor),
                    title: Text(
                      'Ganti Kata Sandi',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _sectionHeader('Umum', isDark),
            SolariumCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.language_rounded,
                        color: Colors.indigoAccent),
                    title: Text(
                      'Bahasa',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      settingsState.language,
                      style: GoogleFonts.plusJakartaSans(fontSize: 12),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      AppPopup.sheet(
                        context,
                        builder: (ctx) => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(height: 12),
                            Text(
                              'Pilih Bahasa',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _languageItem(context, 'Bahasa Indonesia', '🇮🇩',
                                settingsState.language),
                            _languageItem(context, 'English', '🇺🇸',
                                settingsState.language),
                            _languageItem(context, 'العربية', '🇸🇦',
                                settingsState.language),
                            const SizedBox(height: 32),
                          ],
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.help_outline_rounded,
                        color: Colors.orangeAccent),
                    title: Text(
                      'Pusat Bantuan',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _sectionHeader('Tentang Aplikasi', isDark),
            SolariumCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: accentColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.info_outline_rounded,
                            color: accentColor),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SmartSantren v2.1.5',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              'Dibuat dengan ❤️ di Indonesia',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 16),
                  Text(
                    'Terbaru: Optimalisasi dashboard mentor, navigasi M3, dan filter setoran.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: isDark ? Colors.white60 : Colors.black54,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Lihat Changelog Penuh',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: accentColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 100),
          ],
        );
      },
    );
  }

  Widget _sectionHeader(String title, bool isDark) {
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

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.green),
      title: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w600, fontSize: 14),
      ),
      trailing: Switch.adaptive(value: value, onChanged: onChanged),
    );
  }

  Widget _timeButton(
      String label, TimeOfDay time, Function(TimeOfDay?) onPick) {
    return InkWell(
      onTap: () async {
        final t = await showTimePicker(context: context, initialTime: time);
        onPick(t);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '$label: ${time.format(context)}',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Colors.green.shade800,
          ),
        ),
      ),
    );
  }

  Widget _languageItem(
      BuildContext context, String name, String flag, String selected) {
    return ListTile(
      leading: Text(flag, style: const TextStyle(fontSize: 24)),
      title: Text(
        name,
        style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w600, fontSize: 14),
      ),
      trailing: selected == name
          ? const Icon(Icons.check_circle_rounded, color: Colors.green)
          : null,
      onTap: () {
        context.read<SettingsCubit>().setLanguage(name);
        Navigator.pop(context);
        SolariumToast.showInfo(context, 'Bahasa diubah ke $name',
            fromTop: true);
      },
    );
  }
}
