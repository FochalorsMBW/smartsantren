import 'dart:ui';

import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../mentor/data/models/santri_model.dart';
import 'package:smartsantren/core/widgets/solarium_destructive_dialog.dart';
import 'package:smartsantren/core/widgets/solarium_toast.dart';
import 'cubit/admin_cubit.dart';
import 'widgets/admin_common_widgets.dart';
import 'widgets/santri_list_item.dart';

/// Sliver content for Direktori Santri embedded in admin dashboard (single scroll axis).
List<Widget> buildRegisteredSantriDirectorySlivers({
  required BuildContext context,
  required AdminLoaded state,
  required bool isDark,
  required Color accentColor,
  required bool isDesktop,
  required TextEditingController searchController,
  bool includeStandaloneHero = false,
}) {
  final toolbarHeight = isDesktop ? 152.0 : 118.0;

  return [
    if (includeStandaloneHero)
      SliverAppBar(
        expandedHeight: 120,
        backgroundColor: Colors.transparent,
        flexibleSpace: FlexibleSpaceBar(
          background: Padding(
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Direktori Santri',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                Text(
                  'Kelola profil dan personalia',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: isDark ? Colors.white60 : Colors.black45,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    SliverPersistentHeader(
      pinned: true,
      delegate: _SliverSearchDelegate(
        maxHeight: toolbarHeight,
        minHeight: toolbarHeight,
        child: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              color: isDark
                  ? const Color(0xFF1C1917).withValues(alpha: 0.85)
                  : const Color(0xFFFEF3C7).withValues(alpha: 0.85),
              padding: EdgeInsets.fromLTRB(
                isDesktop ? 32 : 16,
                8,
                isDesktop ? 32 : 16,
                8,
              ),
              child: RegisteredSantriToolbar(
                state: state,
                isDark: isDark,
                accentColor: accentColor,
                isDesktop: isDesktop,
                searchController: searchController,
              ),
            ),
          ),
        ),
      ),
    ),
    SliverPadding(
      padding: EdgeInsets.fromLTRB(
        isDesktop ? 32 : 16,
        4,
        isDesktop ? 32 : 16,
        0,
      ),
      sliver: SliverToBoxAdapter(
        child: Text(
          'Menampilkan ${state.santris.length} santri',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white54 : Colors.black45,
          ),
        ),
      ),
    ),
    buildSantriSliverList(
      context,
      state,
      isDark,
      accentColor,
      isDesktop,
      searchController,
    ),
  ];
}

class RegisteredSantriToolbar extends StatelessWidget {
  const RegisteredSantriToolbar({
    super.key,
    required this.state,
    required this.isDark,
    required this.accentColor,
    required this.isDesktop,
    required this.searchController,
  });

  final AdminLoaded state;
  final bool isDark;
  final Color accentColor;
  final bool isDesktop;
  final TextEditingController searchController;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Search Bar ──
        TextField(
          controller: searchController,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Cari nama atau ID santri…',
            prefixIcon:
                Icon(Icons.search_rounded, size: 20, color: accentColor),
            suffixIcon: searchController.text.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.clear_rounded,
                        size: 18,
                        color: isDark ? Colors.white38 : Colors.black38),
                    onPressed: () {
                      searchController.clear();
                      context.read<AdminCubit>().searchUsersAndSantris('');
                    },
                  )
                : null,
            filled: true,
            fillColor: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.black.withValues(alpha: 0.03),
            hintStyle: GoogleFonts.plusJakartaSans(
              color: isDark ? Colors.white38 : Colors.black38,
              fontSize: 14,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: isDark ? Colors.white12 : Colors.black12,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: isDark ? Colors.white12 : Colors.black12,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: accentColor, width: 1.5),
            ),
          ),
          onChanged: (v) {
            EasyDebounce.debounce(
              'admin-search-registered',
              const Duration(milliseconds: 400),
              () => context.read<AdminCubit>().searchUsersAndSantris(v),
            );
          },
        ),
        const SizedBox(height: 8),
        if (isDesktop) ...[
          // ── Desktop: Filter chips row ──
          Row(
            children: [
              // Label
              Icon(Icons.filter_list_rounded,
                  size: 15, color: isDark ? Colors.white54 : Colors.black45),
              const SizedBox(width: 6),
              Text(
                'Filter:',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white54 : Colors.black45,
                ),
              ),
              const SizedBox(width: 8),
              // Filter chips
              Expanded(
                child: SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _filterChip(
                          context,
                          'Semua',
                          state.mentorFilter == 'Semua' &&
                              state.selectedStatus == 'Semua', () {
                        context.read<AdminCubit>().setMentorFilter('Semua');
                        context.read<AdminCubit>().setStatusFilter('Semua');
                      }, accentColor, isDark),
                      const SizedBox(width: 8),
                      _filterChip(
                          context,
                          'Tanpa Mentor',
                          state.mentorFilter == 'Tanpa Mentor',
                          () => context
                              .read<AdminCubit>()
                              .setMentorFilter('Tanpa Mentor'),
                          accentColor,
                          isDark),
                      const SizedBox(width: 8),
                      _filterChip(
                          context,
                          'Aktif',
                          state.selectedStatus == 'Aktif',
                          () => context
                              .read<AdminCubit>()
                              .setStatusFilter('Aktif'),
                          accentColor,
                          isDark),
                      const SizedBox(width: 8),
                      _filterChip(
                          context,
                          'Nonaktif',
                          state.selectedStatus == 'Nonaktif',
                          () => context
                              .read<AdminCubit>()
                              .setStatusFilter('Nonaktif'),
                          accentColor,
                          isDark),
                    ],
                  ),
                ),
              ),
              // ── Vertical Divider ──
              Container(
                height: 24,
                width: 1,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                color: isDark ? Colors.white12 : Colors.black12,
              ),
              // ── Sort control ──
              _buildSortDropdown(context, state, accentColor),
            ],
          ),
        ] else ...[
          // ── Mobile: Sort + Filter side by side ──
          Row(
            children: [
              // Sort button (takes remaining space)
              Expanded(
                child: _buildSortDropdown(context, state, accentColor),
              ),
              const SizedBox(width: 8),
              // Filter button
              _buildMobileFilterButton(context, state, accentColor),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildMobileFilterButton(
    BuildContext context,
    AdminLoaded state,
    Color accentColor,
  ) {
    final hasActiveFilter =
        state.mentorFilter != 'Semua' || state.selectedStatus != 'Semua';
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () =>
            _showMobileFilterSheet(context, state, isDark, accentColor),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: hasActiveFilter
                ? accentColor.withValues(alpha: 0.12)
                : (isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.black.withValues(alpha: 0.03)),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: hasActiveFilter
                  ? accentColor.withValues(alpha: 0.3)
                  : (isDark ? Colors.white12 : Colors.black12),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.filter_list_rounded, size: 16, color: accentColor),
              const SizedBox(width: 6),
              Text(
                'Filter',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: accentColor,
                ),
              ),
              if (hasActiveFilter) ...[
                const SizedBox(width: 6),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: accentColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showMobileFilterSheet(
    BuildContext context,
    AdminLoaded state,
    bool isDark,
    Color accentColor,
  ) {
    AppPopup.sheet<void>(
      context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.filter_list_rounded, size: 20, color: accentColor),
                const SizedBox(width: 10),
                Text(
                  'Filter Santri',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Pilih kategori untuk menyaring daftar santri.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: isDark ? Colors.white54 : Colors.black45,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _filterChip(
                  context,
                  'Semua',
                  state.mentorFilter == 'Semua' &&
                      state.selectedStatus == 'Semua',
                  () {
                    context.read<AdminCubit>().setMentorFilter('Semua');
                    context.read<AdminCubit>().setStatusFilter('Semua');
                    Navigator.pop(ctx);
                  },
                  accentColor,
                  isDark,
                ),
                _filterChip(
                  context,
                  'Tanpa Mentor',
                  state.mentorFilter == 'Tanpa Mentor',
                  () {
                    context.read<AdminCubit>().setMentorFilter('Tanpa Mentor');
                    Navigator.pop(ctx);
                  },
                  accentColor,
                  isDark,
                ),
                _filterChip(
                  context,
                  'Aktif',
                  state.selectedStatus == 'Aktif',
                  () {
                    context.read<AdminCubit>().setStatusFilter('Aktif');
                    Navigator.pop(ctx);
                  },
                  accentColor,
                  isDark,
                ),
                _filterChip(
                  context,
                  'Nonaktif',
                  state.selectedStatus == 'Nonaktif',
                  () {
                    context.read<AdminCubit>().setStatusFilter('Nonaktif');
                    Navigator.pop(ctx);
                  },
                  accentColor,
                  isDark,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(
    BuildContext context,
    String label,
    bool selected,
    VoidCallback onSelected,
    Color accentColor,
    bool isDark,
  ) {
    return ChoiceChip(
      label: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: selected ? FontWeight.bold : FontWeight.w500,
          color: selected
              ? Colors.white
              : (isDark ? Colors.white70 : Colors.black87),
        ),
      ),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: accentColor,
      backgroundColor:
          isDark ? Colors.white12 : Colors.black.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      side: BorderSide.none,
    );
  }

  /// Clear, labeled sort dropdown with directional arrow icon.
  Widget _buildSortDropdown(
    BuildContext context,
    AdminLoaded state,
    Color accentColor,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.read<AdminCubit>().toggleSortOrder(),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.15),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.swap_vert_rounded, size: 16, color: accentColor),
              const SizedBox(width: 6),
              Text(
                'Urut:',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white54 : Colors.black45,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                state.sortAscending ? 'A → Z' : 'Z → A',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: accentColor,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                state.sortAscending
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_upward_rounded,
                size: 13,
                color: accentColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget buildSantriSliverList(
  BuildContext context,
  AdminLoaded state,
  bool isDark,
  Color accentColor,
  bool isDesktop,
  TextEditingController searchController,
) {
  final santris = state.santris;

  if (santris.isEmpty) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person_search_outlined,
                size: 64,
                color: accentColor.withValues(alpha: 0.4),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Tidak ada santri ditemukan',
              style: GoogleFonts.plusJakartaSans(
                color: isDark ? Colors.white70 : Colors.black87,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Coba sesuaikan filter atau cari kata kunci lain',
              style: GoogleFonts.plusJakartaSans(
                color: isDark ? Colors.white38 : Colors.black38,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                context.read<AdminCubit>().searchUsersAndSantris('');
                context.read<AdminCubit>().setMentorFilter('Semua');
                context.read<AdminCubit>().setStatusFilter('Semua');
                searchController.clear();
              },
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Reset Filter'),
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  if (isDesktop) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(32, 8, 32, 24),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 5,
          mainAxisExtent: 76,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          final s = santris[index];
          return SantriListItem(
            santri: s,
            isDark: isDark,
            accentColor: accentColor,
            isCompact: true,
            showAvatar: false,
            useSlidable: true,
            highlightQuery: searchController.text,
            onEdit: () => openSantriEdit(context, s, isDark, accentColor),
            onDelete: () => confirmDeleteForTile(context, s),
            onTap: () =>
                openSantriDetail(context, s, isDark, accentColor, state),
          );
        }, childCount: santris.length),
      ),
    );
  }

  return SliverPadding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    sliver: SliverList.separated(
      itemCount: santris.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final s = santris[index];
        return SizedBox(
          height: 96,
          child: SantriListItem(
            santri: s,
            isDark: isDark,
            accentColor: accentColor,
            isCompact: false,
            showAvatar: true,
            useSlidable: false,
            highlightQuery: searchController.text,
            onEdit: () => openSantriEdit(context, s, isDark, accentColor),
            onDelete: () => confirmDeleteForTile(context, s),
            onTap: () =>
                openSantriDetail(context, s, isDark, accentColor, state),
          ),
        );
      },
    ),
  );
}

void confirmDeleteForTile(BuildContext context, SantriModel s) {
  SolariumDestructiveDialog.show(
    context,
    title: 'Hapus "${s.name}"?',
    content: 'Tindakan ini tidak dapat dibatalkan.',
    onConfirm: () {
      context.read<AdminCubit>().deleteSantri(s.id);
      HapticFeedback.mediumImpact();
      SolariumToast.showSuccess(
        context,
        'Santri telah dihapus',
        fromTop: true,
      );
    },
  );
}

void openSantriDetail(
  BuildContext context,
  SantriModel s,
  bool isDark,
  Color accentColor,
  AdminLoaded state,
) {
  showPersonaliaBottomSheet(context, s, isDark, accentColor, state);
}

void openSantriEdit(
  BuildContext context,
  SantriModel s,
  bool isDark,
  Color accentColor,
) {
  final fields = [
    AdminField(Icons.person_outline, 'Nama Lengkap', s.name, key: 'name'),
    AdminField(
      Icons.location_on_outlined,
      'Tempat Lahir',
      s.personalia['pob'],
      key: 'pob',
    ),
    AdminField(
      Icons.calendar_today_outlined,
      'Tgl Lahir',
      s.personalia['dob'],
      key: 'dob',
    ),
    AdminField(
      Icons.call_outlined,
      'No. HP',
      s.personalia['phone'],
      key: 'phone',
    ),
    AdminField(
      Icons.group_outlined,
      'Wali Santri',
      s.personalia['guardianName'],
      key: 'guardianName',
    ),
    AdminField(
      Icons.history_edu_outlined,
      'Tahun Masuk',
      s.personalia['tahunMasuk'],
      key: 'tahunMasuk',
    ),
    AdminField(
      Icons.flag_outlined,
      'Target Hafalan',
      s.progressList.isNotEmpty ? s.progressList.first.surahName : '-',
      key: 'target',
    ),
  ];

  AppPopup.sheet(
    context,
    builder: (sheetCtx) => AdminEditSheet(
      name: s.name,
      accentColor: accentColor,
      isDark: isDark,
      fields: fields,
      onSave: (updated) => context.read<AdminCubit>().updateSantriPersonalia(
            s.id,
            updated,
          ),
    ),
  );
}

void showPersonaliaBottomSheet(
  BuildContext context,
  SantriModel s,
  bool isDark,
  Color accentColor,
  AdminLoaded state,
) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) => DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (scrollCtx, controller) {
        final isDarkSheet =
            Theme.of(scrollCtx).brightness == Brightness.dark;
        return Container(
          decoration: BoxDecoration(
            color: isDarkSheet
                ? const Color(0xFF1C1917)
                : Colors.white,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: BlocBuilder<AdminCubit, AdminState>(
            builder: (ctx, state) {
              if (state is! AdminLoaded) return const SizedBox.shrink();

              final santri = state.santris.firstWhere(
                (santri) => santri.id == s.id,
                orElse: () => s,
              );

              return ListView(
                controller: controller,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  AdminPersonaliaCard(
                    isDark: isDark,
                    accentColor: accentColor,
                    avatarUrl:
                        santri.photoUrl.isNotEmpty ? santri.photoUrl : null,
                    name: santri.name,
                    subtitle: 'Santri - Aktif',
                    subtitleColor: Colors.green,
                    initiallyExpanded: true,
                    mentorName: () {
                      final ms = state.allMentors
                          .where((m) => m.id == santri.mentorId)
                          .toList();
                      return ms.isEmpty ? null : ms.first.name;
                    }(),
                    onSave: (updated) => context
                        .read<AdminCubit>()
                        .updateSantriPersonalia(santri.id, updated),
                    fields: [
                      AdminField(
                        Icons.badge_outlined,
                        'ID / Kode Unik',
                        santri.id,
                      ),
                      AdminField(
                        Icons.person_outline,
                        'Nama Lengkap',
                        santri.name,
                        key: 'name',
                      ),
                      AdminField(
                        Icons.location_on_outlined,
                        'Tempat Lahir',
                        santri.personalia['pob'],
                        key: 'pob',
                      ),
                      AdminField(
                        Icons.calendar_today_outlined,
                        'Tgl Lahir',
                        santri.personalia['dob'],
                        key: 'dob',
                      ),
                      AdminField(
                        Icons.home_outlined,
                        'Alamat',
                        santri.personalia['alamat'],
                        key: 'alamat',
                      ),
                      AdminField(
                        Icons.phone_outlined,
                        'No. HP',
                        santri.personalia['hp'],
                        key: 'hp',
                      ),
                      AdminField(
                        Icons.family_restroom,
                        'Wali Santri',
                        santri.personalia['wali'],
                        key: 'wali',
                      ),
                      AdminField(
                        Icons.school_outlined,
                        'Tahun Masuk',
                        santri.personalia['tahunMasuk'],
                        key: 'tahunMasuk',
                      ),
                      AdminField(
                        Icons.flag_outlined,
                        'Target Hafalan',
                        santri.progressList.isNotEmpty
                            ? santri.progressList.first.surahName
                            : '-',
                        key: 'target',
                      ),
                    ],
                  ),
                  const SizedBox(height: 100),
                ],
              );
            },
          ),
        );
      },
    ),
  );
}

class _SliverSearchDelegate extends SliverPersistentHeaderDelegate {
  _SliverSearchDelegate({
    required this.child,
    required this.maxHeight,
    required this.minHeight,
  });

  final Widget child;
  final double maxHeight;
  final double minHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox(height: maxHeight, child: child);
  }

  @override
  double get maxExtent => maxHeight;

  @override
  double get minExtent => minHeight;

  @override
  bool shouldRebuild(covariant _SliverSearchDelegate oldDelegate) {
    return oldDelegate.child != child ||
        oldDelegate.maxHeight != maxHeight ||
        oldDelegate.minHeight != minHeight;
  }
}
