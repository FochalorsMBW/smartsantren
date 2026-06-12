import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:smartsantren/core/settings/settings_cubit.dart';
import 'package:smartsantren/core/theme/app_colors.dart';
import 'package:smartsantren/core/theme/app_typography.dart';
import 'package:smartsantren/core/widgets/solarium_background.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';
import 'package:smartsantren/core/widgets/solarium_empty_state.dart';

import '../cubit/notification_cubit.dart';
import '../cubit/notification_state.dart';

class NotificationCenterPage extends StatefulWidget {
  const NotificationCenterPage({super.key});

  @override
  State<NotificationCenterPage> createState() => _NotificationCenterPageState();
}

class _NotificationCenterPageState extends State<NotificationCenterPage> {
  final _searchController = TextEditingController();
  String _query = '';
  String _selectedType = 'Semua';
  bool _unreadOnly = false;

  static const _typeLabels = <String, String?>{
    'Semua': null,
    'Pendaftaran': 'registration',
    'Binaan': 'assignment',
    'Ibadah': 'ibadah',
    'Setoran': 'setoran',
    'Sistem': 'system',
  };

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = theme.colorScheme.primary;
    final notificationsEnabled = _notificationsEnabled(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Riwayat Aktivitas'),
        titleTextStyle: AppTypography.titleLarge(isDark: isDark),
        backgroundColor: AppColors.glassPanel(isDark),
        foregroundColor: AppColors.textPrimary(isDark),
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        actions: [
          BlocBuilder<NotificationCubit, NotificationState>(
            builder: (context, state) {
              final hasUnread =
                  state is NotificationLoaded && state.unreadCount > 0;
              return TextButton(
                onPressed:
                    hasUnread
                        ? () => context.read<NotificationCubit>().markAllRead()
                        : null,
                child: Text(
                  'Tandai semua dibaca',
                  style: AppTypography.labelMedium(
                    color:
                        hasUnread
                            ? accentColor
                            : AppColors.textTertiary(isDark),
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SolariumBackground(
        showOrbs: true,
        animateGradient: false,
        child: BlocBuilder<NotificationCubit, NotificationState>(
          builder: (context, state) {
            final items =
                state is NotificationLoaded
                    ? state.items
                    : <NotificationItem>[];
            final filtered = _filterItems(items);
            final groups = _groupItems(filtered);

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!notificationsEnabled) ...[
                          _DisabledBanner(
                            isDark: isDark,
                            accentColor: accentColor,
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextField(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          onChanged: (value) {
                            setState(() => _query = value.trim().toLowerCase());
                          },
                          style: AppTypography.bodyMedium(isDark: isDark),
                          decoration: InputDecoration(
                            hintText: 'Cari judul atau isi aktivitas...',
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: accentColor,
                            ),
                            suffixIcon:
                                _query.isNotEmpty
                                    ? IconButton(
                                      tooltip: 'Bersihkan pencarian',
                                      icon: const Icon(Icons.clear_rounded),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _query = '');
                                      },
                                    )
                                    : null,
                            filled: true,
                            fillColor: AppColors.surfaceControl(isDark),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: AppColors.border(isDark),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: AppColors.border(isDark),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: accentColor,
                                width: 1.4,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final label in _typeLabels.keys)
                              _FilterChip(
                                label: label,
                                selected: _selectedType == label,
                                isDark: isDark,
                                accentColor: accentColor,
                                onTap:
                                    () => setState(() => _selectedType = label),
                              ),
                            _FilterChip(
                              label: 'Belum dibaca',
                              selected: _unreadOnly,
                              isDark: isDark,
                              accentColor: accentColor,
                              onTap: () {
                                setState(() => _unreadOnly = !_unreadOnly);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (items.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: SolariumEmptyState(
                        icon: Icons.notifications_none_rounded,
                        title: 'Belum ada aktivitas',
                        subtitle:
                            'Aktivitas dari aksi nyata aplikasi akan muncul di sini.',
                      ),
                    ),
                  )
                else if (filtered.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: SolariumEmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'Tidak ada hasil',
                        subtitle:
                            'Coba ubah kata kunci, jenis aktivitas, atau status baca.',
                      ),
                    ),
                  )
                else
                  ...groups.entries.map(
                    (entry) => SliverPadding(
                      padding: const EdgeInsets.fromLTRB(18, 4, 18, 14),
                      sliver: SliverToBoxAdapter(
                        child: _ActivityGroup(
                          title: entry.key,
                          items: entry.value,
                          isDark: isDark,
                          accentColor: accentColor,
                        ),
                      ),
                    ),
                  ),
                const SliverPadding(padding: EdgeInsets.only(bottom: 28)),
              ],
            );
          },
        ),
      ),
    );
  }

  List<NotificationItem> _filterItems(List<NotificationItem> items) {
    final selectedType = _typeLabels[_selectedType];
    return items.where((item) {
      if (selectedType != null && item.type != selectedType) return false;
      if (_unreadOnly && item.isRead) return false;
      if (_query.isEmpty) return true;
      return item.title.toLowerCase().contains(_query) ||
          item.body.toLowerCase().contains(_query);
    }).toList();
  }

  Map<String, List<NotificationItem>> _groupItems(
    List<NotificationItem> items,
  ) {
    final groups = <String, List<NotificationItem>>{};
    for (final item in items) {
      final label = _periodLabel(item.timestamp);
      groups.putIfAbsent(label, () => <NotificationItem>[]).add(item);
    }
    return groups;
  }

  String _periodLabel(DateTime timestamp) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final itemDay = DateTime(timestamp.year, timestamp.month, timestamp.day);
    final days = today.difference(itemDay).inDays;

    if (days <= 0) return 'Hari ini';
    if (days == 1) return 'Kemarin';
    if (days <= 7) return '7 hari terakhir';
    if (days <= 30) return '30 hari terakhir';
    return 'Lebih lama';
  }

  bool _notificationsEnabled(BuildContext context) {
    try {
      return context.watch<SettingsCubit>().state.notificationsEnabled;
    } catch (_) {
      return true;
    }
  }
}

class _DisabledBanner extends StatelessWidget {
  const _DisabledBanner({required this.isDark, required this.accentColor});

  final bool isDark;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return SolariumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(14),
      borderRadius: 18,
      glassVariant: SolariumGlassVariant.panel,
      tintColor: accentColor.withValues(alpha: isDark ? 0.14 : 0.08),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.notifications_off_rounded, color: accentColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Notifikasi aktivitas sedang nonaktif. Aktivitas tetap dicatat, tetapi badge dan panel ringkas disembunyikan.',
              style: AppTypography.bodySmall(isDark: isDark),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.isDark,
    required this.accentColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool isDark;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: accentColor,
      backgroundColor: AppColors.surfaceControl(isDark),
      side: BorderSide(
        color: selected ? accentColor : AppColors.border(isDark),
      ),
      labelStyle: AppTypography.labelSmall(
        color:
            selected
                ? AppColors.onAccent(accentColor)
                : AppColors.textSecondary(isDark),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
    );
  }
}

class _ActivityGroup extends StatelessWidget {
  const _ActivityGroup({
    required this.title,
    required this.items,
    required this.isDark,
    required this.accentColor,
  });

  final String title;
  final List<NotificationItem> items;
  final bool isDark;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 8),
          child: Text(
            title,
            style: AppTypography.labelMedium(color: accentColor),
          ),
        ),
        SolariumCard(
          margin: EdgeInsets.zero,
          padding: EdgeInsets.zero,
          borderRadius: 22,
          glassVariant: SolariumGlassVariant.panel,
          enableBlur: false,
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                _ActivityTile(
                  item: items[i],
                  isDark: isDark,
                  accentColor: accentColor,
                ),
                if (i != items.length - 1)
                  Divider(height: 1, color: AppColors.divider(isDark)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({
    required this.item,
    required this.isDark,
    required this.accentColor,
  });

  final NotificationItem item;
  final bool isDark;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final unread = !item.isRead;
    return InkWell(
      onTap: () => context.read<NotificationCubit>().markRead(item.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: notificationColor(item.type).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                notificationIcon(item.type),
                size: 20,
                color: notificationColor(item.type),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight:
                                unread ? FontWeight.w800 : FontWeight.w600,
                            color: AppColors.textPrimary(isDark),
                          ),
                        ),
                      ),
                      if (unread) ...[
                        const SizedBox(width: 8),
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(top: 5),
                          decoration: BoxDecoration(
                            color: accentColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.body,
                    style: AppTypography.bodySmall(isDark: isDark),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    activityTypeLabel(item.type),
                    style: AppTypography.labelSmall(
                      color: notificationColor(item.type),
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
}

IconData notificationIcon(String type) {
  return switch (type) {
    'assignment' => Icons.group_add_rounded,
    'registration' => Icons.person_add_alt_1_rounded,
    'ibadah' => Icons.event_note_rounded,
    'setoran' => Icons.add_task_rounded,
    'system' => Icons.settings_suggest_rounded,
    _ => Icons.notifications_none_rounded,
  };
}

Color notificationColor(String type) {
  return switch (type) {
    'assignment' => Colors.blue,
    'registration' => Colors.green,
    'ibadah' => Colors.teal,
    'setoran' => Colors.orange,
    'system' => Colors.purple,
    _ => Colors.grey,
  };
}

String activityTypeLabel(String type) {
  return switch (type) {
    'assignment' => 'Binaan',
    'registration' => 'Pendaftaran',
    'ibadah' => 'Ibadah',
    'setoran' => 'Setoran',
    'system' => 'Sistem',
    _ => 'Aktivitas',
  };
}
