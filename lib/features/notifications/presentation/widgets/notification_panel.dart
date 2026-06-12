import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/settings/settings_cubit.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';
import 'package:smartsantren/core/widgets/solarium_empty_state.dart';

import '../cubit/notification_cubit.dart';
import '../cubit/notification_state.dart';
import '../pages/notification_center_page.dart';

class NotificationPanel extends StatelessWidget {
  final VoidCallback? onOpenAll;

  const NotificationPanel({super.key, this.onOpenAll});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = theme.colorScheme.primary;
    final notificationsEnabled = _notificationsEnabled(context);

    return BlocBuilder<NotificationCubit, NotificationState>(
      builder: (context, state) {
        final items =
            state is NotificationLoaded ? state.items : <NotificationItem>[];
        final previewItems = items.take(5).toList();
        final unreadCount = state is NotificationLoaded ? state.unreadCount : 0;

        return SolariumCard(
          width: 360,
          height: 420,
          margin: EdgeInsets.zero,
          padding: EdgeInsets.zero,
          borderRadius: 20,
          tintColor:
              isDark
                  ? theme.colorScheme.surface.withValues(alpha: 0.92)
                  : Colors.white.withValues(alpha: 0.92),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 12, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Notifikasi Aktivitas',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            !notificationsEnabled
                                ? 'Notifikasi aktivitas sedang nonaktif'
                                : unreadCount > 0
                                ? '$unreadCount aktivitas belum dibaca'
                                : 'Semua aktivitas sudah dibaca',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color:
                                  isDark
                                      ? Colors.white60
                                      : const Color(0xFF78716C),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (notificationsEnabled && items.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          context.read<NotificationCubit>().markAllRead();
                        },
                        child: Text(
                          'Tandai dibaca',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: accentColor,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child:
                    !notificationsEnabled
                        ? const _NotificationDisabledState()
                        : items.isEmpty
                        ? LayoutBuilder(
                          builder: (context, constraints) {
                            return SingleChildScrollView(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: constraints.maxHeight,
                                ),
                                child: const Center(
                                  child: SolariumEmptyState(
                                    icon: Icons.notifications_none_rounded,
                                    title: 'Belum ada notifikasi aktivitas',
                                    subtitle:
                                        'Aktivitas penting dari aplikasi akan muncul di sini.',
                                    iconSize: 36,
                                    padding: EdgeInsets.fromLTRB(
                                      20,
                                      16,
                                      20,
                                      12,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        )
                        : ListView.separated(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: previewItems.length,
                          separatorBuilder:
                              (context, index) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final item = previewItems[index];
                            final isUnread = !item.isRead;
                            final hoursAgo =
                                DateTime.now()
                                    .difference(item.timestamp)
                                    .inHours;

                            return InkWell(
                              onTap: () {
                                context.read<NotificationCubit>().markRead(
                                  item.id,
                                );
                              },
                              child: Container(
                                color:
                                    isUnread
                                        ? (isDark
                                            ? accentColor.withValues(
                                              alpha: 0.14,
                                            )
                                            : accentColor.withValues(
                                              alpha: 0.08,
                                            ))
                                        : Colors.transparent,
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor:
                                        isDark
                                            ? Colors.grey.shade800
                                            : Colors.grey.shade200,
                                    child: Icon(
                                      _notificationIcon(item.type),
                                      color: _notificationColor(item.type),
                                      size: 20,
                                    ),
                                  ),
                                  title: Text(
                                    item.title,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontWeight:
                                          isUnread
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                      fontSize: 14,
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4.0),
                                    child: Text(
                                      item.body,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        color:
                                            isDark
                                                ? Colors.grey.shade400
                                                : Colors.grey.shade600,
                                      ),
                                    ),
                                  ),
                                  trailing: Text(
                                    _relativeTimeLabel(hoursAgo),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          isDark
                                              ? Colors.grey.shade500
                                              : Colors.grey.shade400,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                child: Row(
                  children: [
                    Icon(
                      !notificationsEnabled
                          ? Icons.notifications_off_rounded
                          : unreadCount > 0
                          ? Icons.notifications_active_rounded
                          : Icons.done_all_rounded,
                      size: 16,
                      color: accentColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        notificationsEnabled && unreadCount > 0
                            ? 'Tinjau aktivitas terbaru dari aplikasi.'
                            : notificationsEnabled
                            ? 'Panel ini menampilkan 5 aktivitas terbaru.'
                            : 'Aktifkan dari Preferensi Aplikasi untuk menampilkan aktivitas yang dicatat.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color:
                              isDark ? Colors.white60 : const Color(0xFF78716C),
                        ),
                      ),
                    ),
                    if (onOpenAll != null) ...[
                      const SizedBox(width: 10),
                      TextButton(
                        onPressed: onOpenAll,
                        child: Text(
                          'Lihat semua',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: accentColor,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NotificationDisabledState extends StatelessWidget {
  const _NotificationDisabledState();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: const Center(
              child: SolariumEmptyState(
                icon: Icons.notifications_off_rounded,
                title: 'Notifikasi aktivitas nonaktif',
                subtitle:
                    'Aktivitas tetap dicatat, tetapi badge dan daftar disembunyikan sampai fitur ini diaktifkan kembali.',
                iconSize: 36,
                padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
              ),
            ),
          ),
        );
      },
    );
  }
}

String _relativeTimeLabel(int hoursAgo) {
  if (hoursAgo <= 0) return 'Baru saja';
  if (hoursAgo == 1) return '1 jam lalu';
  return '$hoursAgo jam lalu';
}

bool _notificationsEnabled(BuildContext context) {
  try {
    return context.watch<SettingsCubit>().state.notificationsEnabled;
  } catch (_) {
    return true;
  }
}

IconData _notificationIcon(String type) {
  return notificationIcon(type);
}

Color _notificationColor(String type) {
  return notificationColor(type);
}
