import 'dart:ui';

import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:smartsantren/core/theme/app_colors.dart';
import '../../mentor/data/models/santri_model.dart';
import 'package:smartsantren/core/widgets/solarium_avatar.dart';
import 'package:smartsantren/core/widgets/solarium_destructive_dialog.dart';
import 'package:smartsantren/core/widgets/solarium_toast.dart';
import 'package:smartsantren/features/notifications/presentation/cubit/notification_cubit.dart';
import 'cubit/admin_cubit.dart';
import 'widgets/admin_common_widgets.dart';
import 'widgets/santri_list_item.dart';
import 'widgets/west_sumatra_regions.dart';
import '../../../../core/widgets/solarium_card.dart';
import '../../mentor/domain/entities/directory_models.dart';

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
  final toolbarHeight = 168.0;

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
              color: AppColors.glassPanel(isDark),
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
    ...buildSantriSliverList(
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
            hintText: 'Cari nama, ID, mentor, target...',
            prefixIcon: Icon(
              Icons.search_rounded,
              size: 20,
              color: accentColor,
            ),
            suffixIcon:
                searchController.text.isNotEmpty
                    ? IconButton(
                      icon: Icon(
                        Icons.clear_rounded,
                        size: 18,
                        color: isDark ? Colors.white38 : Colors.black38,
                      ),
                      onPressed: () {
                        searchController.clear();
                        context.read<AdminCubit>().searchUsersAndSantris('');
                      },
                    )
                    : null,
            filled: true,
            fillColor: AppColors.surfaceControl(isDark),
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
        const SizedBox(height: 10),
        if (isDesktop) ...[
          // ── Desktop: Filter chips row ──
          Row(
            children: [
              // Label
              Icon(
                Icons.filter_list_rounded,
                size: 15,
                color: isDark ? Colors.white54 : Colors.black45,
              ),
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
                            state.selectedStatus == 'Semua',
                        () {
                          context.read<AdminCubit>().setMentorFilter('Semua');
                          context.read<AdminCubit>().setStatusFilter('Semua');
                        },
                        accentColor,
                        isDark,
                      ),
                      const SizedBox(width: 8),
                      _filterChip(
                        context,
                        'Tanpa Mentor',
                        state.mentorFilter == 'Tanpa Mentor',
                        () => context.read<AdminCubit>().setMentorFilter(
                          'Tanpa Mentor',
                        ),
                        accentColor,
                        isDark,
                      ),
                      const SizedBox(width: 8),
                      _filterChip(
                        context,
                        'Aktif',
                        state.selectedStatus == 'Aktif',
                        () =>
                            context.read<AdminCubit>().setStatusFilter('Aktif'),
                        accentColor,
                        isDark,
                      ),
                      const SizedBox(width: 8),
                      _filterChip(
                        context,
                        'Nonaktif',
                        state.selectedStatus == 'Nonaktif',
                        () => context.read<AdminCubit>().setStatusFilter(
                          'Nonaktif',
                        ),
                        accentColor,
                        isDark,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ] else ...[
          // ── Mobile: filter directly below search ──
          _buildMobileFilterButton(context, state, accentColor),
          const SizedBox(height: 10),
        ],
        _buildCountAndSortRow(context, state, accentColor),
      ],
    );
  }

  Widget _buildCountAndSortRow(
    BuildContext context,
    AdminLoaded state,
    Color accentColor,
  ) {
    final directory = state.santriDirectory;
    final countText =
        directory.totalCount == 0
            ? 'Menampilkan ${directory.items.length} santri'
            : 'Menampilkan ${directory.items.length} dari ${directory.totalCount} santri';

    return Row(
      children: [
        Expanded(
          child: Text(
            countText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white54 : Colors.black45,
            ),
          ),
        ),
        const SizedBox(width: 10),
        _buildSortDropdown(context, state, accentColor),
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
        onTap:
            () => _showMobileFilterSheet(context, state, isDark, accentColor),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color:
                hasActiveFilter
                    ? accentColor.withValues(alpha: 0.12)
                    : AppColors.surfaceControl(isDark),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  hasActiveFilter
                      ? accentColor.withValues(alpha: 0.3)
                      : AppColors.border(isDark),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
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
      builder:
          (ctx) => SolariumCard(
            margin: EdgeInsets.zero,
            borderRadius: 32,
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            enableBlur: true,
            blurSigma: 18,
            glassVariant: SolariumGlassVariant.modal,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.filter_list_rounded,
                      size: 22,
                      color: accentColor,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Filter Santri',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Pilih kategori untuk menyaring daftar santri sesuai kebutuhan Anda.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: isDark ? Colors.white54 : Colors.black45,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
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
                        context.read<AdminCubit>().setMentorFilter(
                          'Tanpa Mentor',
                        );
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
          color:
              selected
                  ? Colors.white
                  : (isDark ? Colors.white70 : Colors.black87),
        ),
      ),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: accentColor,
      backgroundColor: AppColors.surfaceControl(isDark),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      side: BorderSide.none,
    );
  }

  /// Compact sort chip paired with the directory count row.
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
            color: AppColors.surfaceControl(isDark),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border(isDark)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.swap_vert_rounded, size: 16, color: accentColor),
              const SizedBox(width: 6),
              Text(
                'Urut: ${state.sortAscending ? 'A-Z' : 'Z-A'}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: accentColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

List<Widget> buildSantriSliverList(
  BuildContext context,
  AdminLoaded state,
  bool isDark,
  Color accentColor,
  bool isDesktop,
  TextEditingController searchController,
) {
  final directory = state.santriDirectory;
  final santris = directory.items;

  if (directory.isInitialLoading && santris.isEmpty) {
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(vertical: 56),
        sliver: SliverToBoxAdapter(
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2.6,
              color: accentColor,
            ),
          ),
        ),
      ),
    ];
  }

  if (directory.error != null && santris.isEmpty) {
    return [
      SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.wifi_off_rounded, size: 48, color: accentColor),
                const SizedBox(height: 16),
                Text(
                  'Gagal memuat direktori santri',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed:
                      () => context.read<AdminCubit>().refreshSantriDirectory(),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
      ),
    ];
  }

  if (santris.isEmpty) {
    return [
      SliverFillRemaining(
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
      ),
    ];
  }

  final width = MediaQuery.sizeOf(context).width;

  // Responsive grid parameters based on layout width
  final int columns;
  final double mainAxisExtent;
  final double horizontalPadding;
  final bool isCompact;
  final bool showAvatar;
  final bool useSlidable;

  if (width < 360) {
    columns = 1;
    mainAxisExtent = 96;
    horizontalPadding = 16;
    isCompact = false;
    showAvatar = true;
    useSlidable = false;
  } else if (width < 600) {
    columns = 2;
    mainAxisExtent = 76;
    horizontalPadding = 16;
    isCompact = true;
    showAvatar = false;
    useSlidable = false;
  } else if (width < 900) {
    columns = 3;
    mainAxisExtent = 76;
    horizontalPadding = 24;
    isCompact = true;
    showAvatar = false;
    useSlidable = false;
  } else if (width < 1200) {
    columns = 4;
    mainAxisExtent = 76;
    horizontalPadding = 32;
    isCompact = true;
    showAvatar = false;
    useSlidable = false;
  } else {
    columns = 5;
    mainAxisExtent = 76;
    horizontalPadding = 32;
    isCompact = true;
    showAvatar = false;
    useSlidable = false;
  }

  if (columns > 1) {
    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          8,
          horizontalPadding,
          24,
        ),
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisExtent: mainAxisExtent,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          delegate: SliverChildBuilderDelegate((context, index) {
            final s = santris[index];
            return SantriListItem.raw(
              santriId: s.id,
              santriName: s.name,
              santriPhotoUrl: s.photoUrl,
              santriGender: s.gender,
              isDark: isDark,
              accentColor: accentColor,
              isCompact: isCompact,
              showAvatar: showAvatar,
              useSlidable: useSlidable,
              highlightQuery: searchController.text,
              onEdit:
                  () => openSantriEditById(context, s.id, isDark, accentColor),
              onDelete: () => confirmDeleteForTileById(context, s.id, s.name),
              onTap: () => openSantriDetail(context, s, isDark, accentColor),
            );
          }, childCount: santris.length),
        ),
      ),
      _SantriDirectoryFooter(
        directory: directory,
        isDark: isDark,
        accentColor: accentColor,
      ),
    ];
  }

  return [
    SliverPadding(
      padding: EdgeInsets.fromLTRB(horizontalPadding, 8, horizontalPadding, 24),
      sliver: SliverList.separated(
        itemCount: santris.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final s = santris[index];
          return SizedBox(
            height: mainAxisExtent,
            child: SantriListItem.raw(
              santriId: s.id,
              santriName: s.name,
              santriPhotoUrl: s.photoUrl,
              santriGender: s.gender,
              isDark: isDark,
              accentColor: accentColor,
              isCompact: isCompact,
              showAvatar: showAvatar,
              useSlidable: useSlidable,
              highlightQuery: searchController.text,
              onEdit:
                  () => openSantriEditById(context, s.id, isDark, accentColor),
              onDelete: () => confirmDeleteForTileById(context, s.id, s.name),
              onTap: () => openSantriDetail(context, s, isDark, accentColor),
            ),
          );
        },
      ),
    ),
    _SantriDirectoryFooter(
      directory: directory,
      isDark: isDark,
      accentColor: accentColor,
    ),
  ];
}

class _SantriDirectoryFooter extends StatelessWidget {
  const _SantriDirectoryFooter({
    required this.directory,
    required this.isDark,
    required this.accentColor,
  });

  final DirectoryViewState<SantriDirectoryItem> directory;
  final bool isDark;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    if (directory.isLoadingMore) {
      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        sliver: SliverToBoxAdapter(
          child: Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: accentColor,
              ),
            ),
          ),
        ),
      );
    }

    if (directory.error != null && directory.items.isNotEmpty) {
      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        sliver: SliverToBoxAdapter(
          child: Center(
            child: OutlinedButton.icon(
              onPressed:
                  () => context.read<AdminCubit>().loadMoreSantriDirectory(),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Coba Lagi'),
              style: OutlinedButton.styleFrom(foregroundColor: accentColor),
            ),
          ),
        ),
      );
    }

    if (!directory.hasMore && directory.items.isNotEmpty) {
      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        sliver: SliverToBoxAdapter(
          child: Center(
            child: Text(
              'Semua santri sudah ditampilkan',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white38 : Colors.black38,
              ),
            ),
          ),
        ),
      );
    }

    return const SliverToBoxAdapter(child: SizedBox.shrink());
  }
}

void confirmDeleteForTile(BuildContext context, SantriModel s) {
  confirmDeleteForTileById(context, s.id, s.name);
}

void confirmDeleteForTileById(BuildContext context, String id, String name) {
  SolariumDestructiveDialog.show(
    context,
    title: 'Hapus "$name"?',
    content: 'Tindakan ini tidak dapat dibatalkan.',
    onConfirm: () {
      context.read<AdminCubit>().deleteSantri(id);
      context.read<NotificationCubit>().addNotification(
        type: 'system',
        title: 'Data Santri Dihapus',
        body: '$name dihapus dari direktori santri.',
      );
      HapticFeedback.mediumImpact();
      SolariumToast.showSuccess(context, 'Santri telah dihapus', fromTop: true);
    },
  );
}

void openSantriDetail(
  BuildContext context,
  SantriDirectoryItem item,
  bool isDark,
  Color accentColor,
) {
  showPersonaliaBottomSheet(context, item, isDark, accentColor);
}

void openSantriEditById(
  BuildContext context,
  String id,
  bool isDark,
  Color accentColor,
) async {
  final santri = await context.read<AdminCubit>().repository.fetchSantriDetail(
    id,
  );
  if (!context.mounted || santri == null) return;
  openSantriEdit(context, santri, isDark, accentColor);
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
      Icons.location_city_outlined,
      'Kabupaten/Kota',
      s.personalia['regency'],
      key: 'regency',
    ),
    AdminField(
      Icons.map_outlined,
      'Kecamatan',
      s.personalia['district'],
      key: 'district',
    ),
    AdminField(
      Icons.home_outlined,
      'Nagari/Kelurahan & Detail',
      s.personalia['address_detail'],
      key: 'address_detail',
    ),
    AdminField(
      Icons.call_outlined,
      'No. HP',
      s.personalia['phone'] ?? s.personalia['hp'],
      key: 'phone',
    ),
    AdminField(
      Icons.group_outlined,
      'Wali Santri',
      s.personalia['guardianName'] ?? s.personalia['wali'],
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
    builder:
        (sheetCtx) => SolariumCard(
          margin: EdgeInsets.zero,
          borderRadius: 28,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          enableBlur: true,
          blurSigma: 18,
          glassVariant: SolariumGlassVariant.modal,
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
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
                const SizedBox(height: 16),
                AdminEditSheet(
                  name: s.name,
                  accentColor: accentColor,
                  isDark: isDark,
                  fields: fields,
                  onSave: (updated) {
                    context.read<AdminCubit>().updateSantriPersonalia(
                      s.id,
                      _normalizeSantriPersonaliaUpdate(updated),
                    );
                    context.read<NotificationCubit>().addNotification(
                      type: 'system',
                      title: 'Data Santri Diperbarui',
                      body: 'Data ${s.name} diperbarui oleh admin.',
                    );
                  },
                ),
              ],
            ),
          ),
        ),
  );
}

class _SantriDetailActionBar extends StatelessWidget {
  const _SantriDetailActionBar({
    required this.accentColor,
    required this.isDark,
    required this.onEdit,
    required this.onDelete,
  });

  final Color accentColor;
  final bool isDark;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.surfaceControl(isDark),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border(isDark)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SantriDetailActionButton(
              icon: Icons.edit_rounded,
              label: 'Edit',
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              backgroundColor: accentColor,
              onTap: onEdit,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _SantriDetailActionButton(
              icon: Icons.delete_outline_rounded,
              label: 'Hapus',
              foregroundColor: Colors.redAccent,
              backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
              borderColor: Colors.redAccent.withValues(alpha: 0.35),
              onTap: onDelete,
            ),
          ),
        ],
      ),
    );
  }
}

class _SantriDetailActionButton extends StatelessWidget {
  const _SantriDetailActionButton({
    required this.icon,
    required this.label,
    required this.foregroundColor,
    required this.backgroundColor,
    required this.onTap,
    this.borderColor,
  });

  final IconData icon;
  final String label;
  final Color foregroundColor;
  final Color backgroundColor;
  final Color? borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 42,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border:
                borderColor == null
                    ? null
                    : Border.all(color: borderColor!, width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: foregroundColor),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: foregroundColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void showPersonaliaBottomSheet(
  BuildContext context,
  SantriDirectoryItem item,
  bool isDark,
  Color accentColor,
) {
  final detailFuture = context.read<AdminCubit>().repository.fetchSantriDetail(
    item.id,
  );

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder:
        (sheetCtx) => DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.48,
          maxChildSize: 0.9,
          builder: (scrollCtx, controller) {
            return SolariumCard(
              margin: EdgeInsets.zero,
              borderRadius: 32,
              padding: EdgeInsets.zero,
              enableBlur: true,
              blurSigma: 18,
              glassVariant: SolariumGlassVariant.modal,
              child: FutureBuilder<SantriModel?>(
                future: detailFuture,
                builder: (ctx, snapshot) {
                  return ListView(
                    controller: controller,
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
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
                      const SizedBox(height: 16),
                      if (snapshot.connectionState != ConnectionState.done)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 56),
                          child: Column(
                            children: [
                              CircularProgressIndicator(
                                strokeWidth: 2.6,
                                color: accentColor,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Memuat detail santri...',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color:
                                      isDark ? Colors.white54 : Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (!snapshot.hasData)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 56),
                          child: Column(
                            children: [
                              Icon(
                                Icons.person_off_rounded,
                                size: 42,
                                color: accentColor,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Detail santri tidak ditemukan',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color:
                                      isDark ? Colors.white70 : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        )
                      else ...[
                        _SantriDetailContent(
                          santri: snapshot.data!,
                          fallbackMentorName: item.mentorName,
                          isDark: isDark,
                          accentColor: accentColor,
                          sheetContext: sheetCtx,
                        ),
                        const SizedBox(height: 100),
                      ],
                    ],
                  );
                },
              ),
            );
          },
        ),
  );
}

class _SantriDetailContent extends StatelessWidget {
  const _SantriDetailContent({
    required this.santri,
    required this.fallbackMentorName,
    required this.isDark,
    required this.accentColor,
    required this.sheetContext,
  });

  final SantriModel santri;
  final String? fallbackMentorName;
  final bool isDark;
  final Color accentColor;
  final BuildContext sheetContext;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SantriDetailActionBar(
          accentColor: accentColor,
          isDark: isDark,
          onEdit: () {
            HapticFeedback.selectionClick();
            Navigator.pop(sheetContext);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) {
                openSantriEdit(context, santri, isDark, accentColor);
              }
            });
          },
          onDelete: () {
            HapticFeedback.selectionClick();
            Navigator.pop(sheetContext);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) {
                confirmDeleteForTile(context, santri);
              }
            });
          },
        ),
        const SizedBox(height: 12),
        AdminPersonaliaCard(
          isDark: isDark,
          accentColor: accentColor,
          avatarUrl: santri.photoUrl.isNotEmpty ? santri.photoUrl : null,
          avatarRole: SolariumAvatarRole.santri,
          avatarGender: SolariumAvatarGenderParser.fromValue(
            santri.personalia['gender'],
          ),
          name: santri.name,
          subtitle: 'Santri - Aktif',
          subtitleColor: Colors.green,
          initiallyExpanded: true,
          mentorName: fallbackMentorName,
          onSave:
              (updated) => context.read<AdminCubit>().updateSantriPersonalia(
                santri.id,
                _normalizeSantriPersonaliaUpdate(updated),
              ),
          fields: [
            AdminField(Icons.badge_outlined, 'ID / Kode Unik', santri.id),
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
              Icons.location_city_outlined,
              'Kabupaten/Kota',
              santri.personalia['regency'],
              key: 'regency',
            ),
            AdminField(
              Icons.map_outlined,
              'Kecamatan',
              santri.personalia['district'],
              key: 'district',
            ),
            AdminField(
              Icons.home_outlined,
              'Nagari/Kelurahan & Detail',
              santri.personalia['address_detail'],
              key: 'address_detail',
            ),
            if (!_hasStructuredAddress(santri.personalia) &&
                _legacyAddressValue(santri.personalia) != null)
              AdminField(
                Icons.home_work_outlined,
                'Alamat Tersimpan',
                _legacyAddressValue(santri.personalia),
              ),
            AdminField(
              Icons.phone_outlined,
              'No. HP',
              santri.personalia['phone'] ?? santri.personalia['hp'],
              key: 'hp',
            ),
            AdminField(
              Icons.family_restroom,
              'Wali Santri',
              santri.personalia['guardianName'] ?? santri.personalia['wali'],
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
      ],
    );
  }
}

Map<String, String> _normalizeSantriPersonaliaUpdate(
  Map<String, String> updated,
) {
  final normalized = <String, String>{...updated};
  final phone = normalized['phone'] ?? normalized['hp'];
  if (phone != null) {
    normalized['phone'] = phone;
    normalized['hp'] = phone;
  }
  final guardian = normalized['guardianName'] ?? normalized['wali'];
  if (guardian != null) {
    normalized['guardianName'] = guardian;
    normalized['wali'] = guardian;
  }
  final address = normalized['address'] ?? normalized['alamat'];
  final hasStructuredAddress =
      normalized.containsKey('regency') ||
      normalized.containsKey('district') ||
      normalized.containsKey('address_detail');
  if (hasStructuredAddress) {
    final regency = normalized['regency']?.trim() ?? '';
    final district = normalized['district']?.trim() ?? '';
    final detail = normalized['address_detail']?.trim() ?? '';
    final hasAddressValue =
        regency.isNotEmpty || district.isNotEmpty || detail.isNotEmpty;
    if (hasAddressValue) {
      normalized['province'] = westSumatraProvinceName;
      final addressParts = [
        detail,
        district,
        regency,
        westSumatraProvinceName,
      ].where((part) => part.isNotEmpty);
      final structuredAddress = addressParts.join(', ');
      normalized['address'] = structuredAddress;
      normalized['alamat'] = structuredAddress;
    }
  } else if (address != null) {
    normalized['address'] = address;
    normalized['alamat'] = address;
  }
  final entryYear = int.tryParse(normalized['tahunMasuk'] ?? '');
  if (entryYear != null) {
    final currentYear = DateTime.now().year;
    normalized['tahunMasuk'] = entryYear.clamp(1900, currentYear).toString();
  }
  return normalized;
}

bool _hasStructuredAddress(Map<String, String> personalia) {
  return (personalia['regency']?.trim().isNotEmpty ?? false) ||
      (personalia['district']?.trim().isNotEmpty ?? false) ||
      (personalia['address_detail']?.trim().isNotEmpty ?? false);
}

String? _legacyAddressValue(Map<String, String> personalia) {
  final address = personalia['address'] ?? personalia['alamat'];
  if (address == null || address.trim().isEmpty) return null;
  return address;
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
