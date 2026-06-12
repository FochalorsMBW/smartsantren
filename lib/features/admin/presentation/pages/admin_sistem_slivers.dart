import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:smartsantren/core/theme/app_colors.dart';
import 'package:smartsantren/core/theme/app_typography.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';
import 'package:smartsantren/core/access/access_cubit.dart';
import 'package:smartsantren/core/widgets/maintenance_mode_dialog.dart';
import 'package:smartsantren/core/widgets/solarium_route.dart';
import 'package:smartsantren/core/widgets/solarium_toast.dart';

import 'package:smartsantren/features/admin/presentation/cubit/admin_cubit.dart';
import 'package:smartsantren/features/admin/presentation/widgets/admin_ui_tokens.dart';
import 'package:smartsantren/features/auth/data/models/user_model.dart';
import 'package:smartsantren/features/notifications/presentation/cubit/notification_cubit.dart';
import 'package:smartsantren/features/notifications/presentation/pages/notification_center_page.dart';

/// Admin Settings & Hierarki slivers — extracted from admin_dashboard_page.dart.
///
/// Contains:
/// - [buildAdminSettingsSlivers] — settings tile list (Identitas Pondok, Akses, etc.)
/// - [buildAdminHierarkiSlivers] — hierarki & access permissions grid

List<Widget> buildAdminSettingsSlivers({
  required BuildContext context,
  required bool isDark,
  required Color accentColor,
  required bool isDesktop,
  required ValueNotifier<String> pondokName,
  required ValueNotifier<String> pondokAddress,
  required ValueNotifier<String> pondokContact,
  required ValueChanged<String> onMenuSelected,
}) {
  return [
    SliverPadding(
      padding: const EdgeInsets.all(24),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pengaturan Sistem',
              style: AppTypography.displayMedium(isDark: isDark),
            ),
            const SizedBox(height: 6),
            Text(
              'Konfigurasi parameter operasional SmartSantren.',
              style: AppTypography.bodySmall(isDark: isDark),
            ),
            const SizedBox(height: 32),

            // Kategori: Identitas Pondok
            _SettingsCategory(
              title: 'Identitas Pondok',
              icon: Icons.account_balance_rounded,
              accentColor: accentColor,
              isDark: isDark,
              children: [
                ValueListenableBuilder<String>(
                  valueListenable: pondokName,
                  builder: (context, name, _) {
                    return _SettingsTile(
                      label: 'Nama Pondok',
                      subLabel: name,
                      trailing: Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textTertiary(isDark),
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
                ValueListenableBuilder<String>(
                  valueListenable: pondokAddress,
                  builder: (context, address, _) {
                    return _SettingsTile(
                      label: 'Alamat',
                      subLabel: address,
                      trailing: Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textTertiary(isDark),
                      ),
                      onTap: () async {
                        final result = await _showEditDialog(
                          context,
                          'Alamat Pondok',
                          address == 'Belum diisi' ? '' : address,
                        );
                        if (result != null) {
                          pondokAddress.value =
                              result.trim().isEmpty ? 'Belum diisi' : result;
                        }
                      },
                      isDark: isDark,
                    );
                  },
                ),
                ValueListenableBuilder<String>(
                  valueListenable: pondokContact,
                  builder: (context, contact, _) {
                    return _SettingsTile(
                      label: 'Website & Kontak',
                      subLabel: contact,
                      trailing: Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textTertiary(isDark),
                      ),
                      onTap: () async {
                        final result = await _showEditDialog(
                          context,
                          'Website & Kontak',
                          contact == 'Belum diisi' ? '' : contact,
                        );
                        if (result != null) {
                          pondokContact.value =
                              result.trim().isEmpty ? 'Belum diisi' : result;
                        }
                      },
                      isDark: isDark,
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Kategori: Akses & Sistem
            _SettingsCategory(
              title: 'Akses & Sistem',
              icon: Icons.security_rounded,
              accentColor: accentColor,
              isDark: isDark,
              children: [
                _SettingsTile(
                  label: 'Hierarki & Akses Peran',
                  subLabel: 'Konfigurasi tingkatan & izin role',
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textTertiary(isDark),
                  ),
                  onTap: () => onMenuSelected('Hierarki & Akses'),
                  isDark: isDark,
                ),
                BlocBuilder<AccessCubit, AccessState>(
                  builder: (context, accessState) {
                    final enabled = accessState.adminCanResetPasswords;
                    return _SettingsTile(
                      label: 'Reset Password Mentor',
                      subLabel:
                          enabled
                              ? 'Atur password lokal mentor untuk V1 offline'
                              : 'Izin reset password mentor sedang nonaktif',
                      trailing:
                          enabled
                              ? Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.textTertiary(isDark),
                              )
                              : _DisabledPill(isDark: isDark),
                      onTap:
                          enabled
                              ? () => _showResetPasswordSheet(
                                context,
                                isDark,
                                accentColor,
                              )
                              : () => AppPopup.info(
                                context,
                                'Izin reset password mentor sedang dinonaktifkan.',
                              ),
                      isDark: isDark,
                    );
                  },
                ),
                _SettingsTile(
                  label: 'Log Aktivitas Lokal',
                  subLabel: 'Membuka inbox aktivitas dari aksi nyata aplikasi',
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textTertiary(isDark),
                  ),
                  onTap:
                      () => pushSolariumPage(
                        context,
                        const NotificationCenterPage(),
                      ),
                  isDark: isDark,
                ),
                BlocBuilder<AccessCubit, AccessState>(
                  builder: (context, accessState) {
                    final mode = accessState.maintenanceMode;
                    return _SettingsTile(
                      label: 'Mode Perawatan',
                      subLabel:
                          mode
                              ? 'Sistem dalam perawatan'
                              : 'Sistem berjalan normal',
                      trailing: Switch(
                        value: mode,
                        activeThumbColor: Colors.amber,
                        activeTrackColor: Colors.amber.withValues(alpha: 0.35),
                        onChanged: (v) {
                          showDialog(
                            context: context,
                            barrierColor: Colors.black.withValues(alpha: 0.8),
                            builder:
                                (_) => MaintenanceModeDialog(
                                  isActivating: v,
                                  onConfirm: () {
                                    context
                                        .read<AccessCubit>()
                                        .togglePermission('maintenanceMode', v);
                                    context.read<NotificationCubit>().addNotification(
                                      type: 'system',
                                      title:
                                          v
                                              ? 'Mode Perawatan Aktif'
                                              : 'Mode Perawatan Nonaktif',
                                      body:
                                          v
                                              ? 'Sistem dibatasi untuk pengguna non-admin.'
                                              : 'Sistem kembali berjalan normal.',
                                    );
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

            _SettingsCategory(
              title: 'Scope V1',
              icon: Icons.rule_folder_rounded,
              accentColor: accentColor,
              isDark: isDark,
              children: [
                _SettingsTile(
                  label: 'Akses Santri Langsung',
                  subLabel: 'Diarsipkan mengikuti kebijakan zero gadget pondok',
                  trailing: _ScopeStatusPill(
                    label: 'Diarsipkan',
                    color: Colors.orange,
                    isDark: isDark,
                  ),
                  isDark: isDark,
                ),
                _SettingsTile(
                  label: 'Registrasi Publik Santri',
                  subLabel: 'Akun santri dibuat oleh admin atau mentor',
                  trailing: _ScopeStatusPill(
                    label: 'Diarsipkan',
                    color: Colors.orange,
                    isDark: isDark,
                  ),
                  isDark: isDark,
                ),
                _SettingsTile(
                  label: 'Modul Keuangan',
                  subLabel: 'Belum menjadi fitur aktif pada V1 lokal',
                  trailing: _ScopeStatusPill(
                    label: 'Segera hadir',
                    color: accentColor,
                    isDark: isDark,
                  ),
                  isDark: isDark,
                ),
                _SettingsTile(
                  label: 'Pengumuman',
                  subLabel: 'Belum menjadi modul aktif pada V1 lokal',
                  trailing: _ScopeStatusPill(
                    label: 'Segera hadir',
                    color: accentColor,
                    isDark: isDark,
                  ),
                  isDark: isDark,
                ),
                _SettingsTile(
                  label: 'Backup Cloud',
                  subLabel: 'Disembunyikan dari V1; data memakai storage lokal',
                  trailing: _ScopeStatusPill(
                    label: 'Disembunyikan',
                    color: Colors.blueGrey,
                    isDark: isDark,
                  ),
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

// ─── Hierarki & Akses ──────────────────────────────────────────────────────

List<Widget> buildAdminHierarkiSlivers({
  required BuildContext context,
  required bool isDark,
  required Color accentColor,
  required bool isDesktop,
  required ValueChanged<String> onMenuSelected,
}) {
  final pageWidth = MediaQuery.sizeOf(context).width;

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
                    color: AppColors.textSecondary(isDark),
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Hierarki & Akses Peran',
                    style:
                        pageWidth < 360
                            ? AppTypography.displayMedium(isDark: isDark)
                            : AppTypography.displayLarge(isDark: isDark),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Konfigurasi tingkatan hierarki dan izin operasional sistem.',
              style: AppTypography.bodySmall(isDark: isDark),
            ),
            const SizedBox(height: 32),
            SolariumCard(
              glassVariant: SolariumGlassVariant.panel,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.account_tree_rounded, color: accentColor),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Tingkatan Hierarki',
                          style: AppTypography.titleMedium(isDark: isDark),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _roleItemHierarki(
                    'Super Admin',
                    'Akses penuh ke seluruh sistem & audit log',
                    Icons.verified_user,
                    Colors.purple,
                    true,
                    isDark,
                  ),
                  _roleItemHierarki(
                    'Administrator',
                    'Manajemen operasional harian & data master',
                    Icons.admin_panel_settings,
                    accentColor,
                    false,
                    isDark,
                  ),
                  _roleItemHierarki(
                    'Mentor',
                    'Manajemen akademik & bimbingan santri',
                    Icons.school_rounded,
                    Colors.green,
                    false,
                    isDark,
                  ),
                  _roleItemHierarki(
                    'Santri',
                    'Data santri dikelola admin dan mentor; akses aplikasi langsung diarsipkan mengikuti kebijakan zero gadget.',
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
                      style: AppTypography.displaySmall(isDark: isDark),
                    ),
                    const SizedBox(height: 16),
                    _permissionCardsLayout(
                      isDesktop: isDesktop,
                      cards: [
                        _permissionCard(
                          'Edit Data Santri',
                          Icons.edit_document,
                          accentColor,
                          access.mentorCanEditSantri,
                          isDark,
                          (v) => context.read<AccessCubit>().togglePermission(
                            'mentorCanEditSantri',
                            v,
                          ),
                        ),
                        _permissionCard(
                          'Hapus Data Santri',
                          Icons.delete_sweep_rounded,
                          Colors.redAccent,
                          access.mentorCanDeleteSantri,
                          isDark,
                          (v) => context.read<AccessCubit>().togglePermission(
                            'mentorCanDeleteSantri',
                            v,
                          ),
                        ),
                        _permissionCard(
                          'Input Setoran',
                          Icons.menu_book_rounded,
                          Colors.green,
                          access.mentorCanInputSetoran,
                          isDark,
                          (v) => context.read<AccessCubit>().togglePermission(
                            'mentorCanInputSetoran',
                            v,
                          ),
                        ),
                        _permissionCard(
                          'Transfer Santri',
                          Icons.sync_alt_rounded,
                          Colors.orange,
                          access.mentorCanTransferSantri,
                          isDark,
                          (v) => context.read<AccessCubit>().togglePermission(
                            'mentorCanTransferSantri',
                            v,
                          ),
                        ),
                        _permissionComingSoonCard(
                          'Lihat Keuangan',
                          Icons.account_balance_wallet_rounded,
                          Colors.teal,
                          isDark,
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'Izin Akses Administrator',
                      style: AppTypography.displaySmall(isDark: isDark),
                    ),
                    const SizedBox(height: 16),
                    _permissionCardsLayout(
                      isDesktop: isDesktop,
                      cards: [
                        _permissionCard(
                          'Ekspor Data',
                          Icons.ios_share_rounded,
                          Colors.purple,
                          access.adminCanExportData,
                          isDark,
                          (v) => context.read<AccessCubit>().togglePermission(
                            'adminCanExportData',
                            v,
                          ),
                        ),
                        _permissionCard(
                          'Reset Password Mentor',
                          Icons.lock_reset_rounded,
                          Colors.deepOrange,
                          access.adminCanResetPasswords,
                          isDark,
                          (v) => context.read<AccessCubit>().togglePermission(
                            'adminCanResetPasswords',
                            v,
                          ),
                        ),
                        _permissionComingSoonCard(
                          'Kelola Pengumuman',
                          Icons.campaign_rounded,
                          Colors.pinkAccent,
                          isDark,
                        ),
                      ],
                    ),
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

// ─── Private Widgets ───────────────────────────────────────────────────────

class _SettingsCategory extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  final Color accentColor;
  final bool isDark;

  const _SettingsCategory({
    required this.title,
    required this.icon,
    required this.children,
    required this.accentColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return SolariumCard(
      padding: EdgeInsets.zero,
      glassVariant: SolariumGlassVariant.panel,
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
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleMedium(isDark: isDark),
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
}

class _SettingsTile extends StatelessWidget {
  final String label;
  final String? subLabel;
  final Widget trailing;
  final VoidCallback? onTap;
  final bool isDark;

  const _SettingsTile({
    required this.label,
    this.subLabel,
    required this.trailing,
    this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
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
                  Text(label, style: AppTypography.bodyBold(isDark: isDark)),
                  if (subLabel != null)
                    Text(
                      subLabel!,
                      style: AppTypography.labelMedium(isDark: isDark),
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
}

class _ComingSoonPill extends StatelessWidget {
  final bool isDark;

  const _ComingSoonPill({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final accentColor = Theme.of(context).colorScheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: isDark ? 0.14 : 0.09),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: accentColor.withValues(alpha: 0.18)),
      ),
      child: Text(
        'Segera hadir',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: accentColor,
        ),
      ),
    );
  }
}

class _DisabledPill extends StatelessWidget {
  final bool isDark;

  const _DisabledPill({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color:
            isDark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.black.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.borderSubtle(isDark)),
      ),
      child: Text(
        'Nonaktif',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: AppColors.textTertiary(isDark),
        ),
      ),
    );
  }
}

class _ScopeStatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final bool isDark;

  const _ScopeStatusPill({
    required this.label,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.16 : 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

void _showResetPasswordSheet(
  BuildContext context,
  bool isDark,
  Color accentColor,
) {
  final users =
      context
          .read<AdminCubit>()
          .repository
          .users
          .where((user) => user.role == UserRole.mentor)
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));

  AppPopup.sheet(
    context,
    builder:
        (sheetContext) => SafeArea(
          top: false,
          child: SolariumCard(
            glassVariant: SolariumGlassVariant.modal,
            enableBlur: true,
            blurSigma: 18,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
            borderRadius: 28,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 520),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.textCaption(isDark),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Reset Password Mentor',
                    style: AppTypography.titleMedium(isDark: isDark),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Atur password lokal mentor untuk V1 demo/offline. Santri tidak memakai akses langsung.',
                    style: AppTypography.bodySmall(isDark: isDark),
                  ),
                  const SizedBox(height: 16),
                  Flexible(
                    child:
                        users.isEmpty
                            ? Center(
                              child: Text(
                                'Belum ada mentor yang bisa direset.',
                                style: AppTypography.bodySmall(isDark: isDark),
                              ),
                            )
                            : ListView.separated(
                              itemCount: users.length,
                              separatorBuilder:
                                  (_, _) => Divider(
                                    height: 1,
                                    color: AppColors.divider(isDark),
                                  ),
                              itemBuilder: (context, index) {
                                final user = users[index];
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(
                                    user.role == UserRole.mentor
                                        ? Icons.school_rounded
                                        : Icons.person_rounded,
                                    color: accentColor,
                                  ),
                                  title: Text(
                                    user.name,
                                    style: AppTypography.bodyBold(
                                      isDark: isDark,
                                    ),
                                  ),
                                  subtitle: Text(
                                    'Mentor',
                                    style: AppTypography.labelMedium(
                                      isDark: isDark,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.lock_reset_rounded,
                                  ),
                                  onTap: () async {
                                    final password = await _showEditDialog(
                                      context,
                                      'Password Baru ${user.name}',
                                      user.personalia['password'] ?? '',
                                    );
                                    if (password == null) return;
                                    if (password.trim().length < 6) {
                                      if (context.mounted) {
                                        AppPopup.error(
                                          context,
                                          'Password minimal 6 karakter.',
                                        );
                                      }
                                      return;
                                    }
                                    if (!context.mounted) return;
                                    if (!context
                                        .read<AccessCubit>()
                                        .state
                                        .adminCanResetPasswords) {
                                      AppPopup.info(
                                        context,
                                        'Izin reset password mentor sedang dinonaktifkan.',
                                      );
                                      return;
                                    }
                                    final success = context
                                        .read<AdminCubit>()
                                        .updateUserPersonalia(user.id, {
                                          'password': password.trim(),
                                        });
                                    if (!success) {
                                      AppPopup.info(
                                        context,
                                        'Izin reset password mentor sedang dinonaktifkan.',
                                      );
                                      return;
                                    }
                                    context
                                        .read<NotificationCubit>()
                                        .addNotification(
                                          type: 'system',
                                          title: 'Password Pengguna Direset',
                                          body:
                                              'Password ${user.name} diperbarui oleh admin.',
                                        );
                                    AppPopup.success(
                                      context,
                                      'Password ${user.name} diperbarui.',
                                    );
                                  },
                                );
                              },
                            ),
                  ),
                ],
              ),
            ),
          ),
        ),
  );
}

Widget _roleItemHierarki(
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
            borderRadius: BorderRadius.circular(AdminUiTokens.compactRadius),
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
                style: AppTypography.titleSmall(isDark: isDark),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                subtitle,
                style: AppTypography.labelMedium(isDark: isDark),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (!isTop)
          Icon(
            Icons.lock_open_rounded,
            color: color.withValues(alpha: 0.5),
            size: 16,
          ),
      ],
    ),
  );
}

Widget _permissionCardsLayout({
  required bool isDesktop,
  required List<Widget> cards,
}) {
  return LayoutBuilder(
    builder: (context, constraints) {
      final columns =
          constraints.maxWidth >= 720
              ? 3
              : constraints.maxWidth >= 600
              ? 2
              : 1;

      if (columns <= 1) {
        return Column(
          children: [
            for (var index = 0; index < cards.length; index++)
              Padding(
                padding: EdgeInsets.only(
                  bottom: index == cards.length - 1 ? 0 : 12,
                ),
                child: cards[index],
              ),
          ],
        );
      }

      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: columns,
        crossAxisSpacing: isDesktop ? 16 : 12,
        mainAxisSpacing: isDesktop ? 16 : 12,
        childAspectRatio: isDesktop ? 2.5 : 2.1,
        children: cards,
      );
    },
  );
}

Widget _permissionCard(
  String title,
  IconData icon,
  Color color,
  bool isEnabled,
  bool isDark,
  Function(bool) onChanged,
) {
  return SolariumCard(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    glassVariant: SolariumGlassVariant.panel,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AdminUiTokens.compactRadius),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: AppTypography.bodyBold(isDark: isDark),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 48,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Switch.adaptive(
              value: isEnabled,
              onChanged: onChanged,
              activeThumbColor: color,
              activeTrackColor: color.withValues(alpha: 0.35),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _permissionComingSoonCard(
  String title,
  IconData icon,
  Color color,
  bool isDark,
) {
  return SolariumCard(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    glassVariant: SolariumGlassVariant.panel,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AdminUiTokens.compactRadius),
          ),
          child: Icon(icon, color: color.withValues(alpha: 0.72), size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: AppTypography.bodyBold(
              isDark: isDark,
            ).copyWith(color: AppColors.textSecondary(isDark)),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        _ComingSoonPill(isDark: isDark),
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
  final accentColor = Theme.of(context).colorScheme.primary;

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
              blurSigma: 18,
              glassVariant: SolariumGlassVariant.modal,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Edit $title',
                    style: AppTypography.displaySmall(isDark: isDark),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    style: AppTypography.bodyMedium(isDark: isDark),
                    decoration: adminInputDecoration(
                      context,
                      labelText: title,
                      accentColor: accentColor,
                      fillColor: AppColors.surfaceControl(isDark),
                      labelStyle: GoogleFonts.plusJakartaSans(
                        color: AppColors.textSecondary(isDark),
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
                          style: AppTypography.bodyBold(
                            color: AppColors.textSecondary(isDark),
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
                            borderRadius: BorderRadius.circular(
                              AdminUiTokens.controlRadius,
                            ),
                          ),
                        ),
                        child: Text(
                          'Simpan',
                          style: AppTypography.bodyBold(color: Colors.white),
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
