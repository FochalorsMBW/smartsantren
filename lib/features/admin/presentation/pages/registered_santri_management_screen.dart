import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_debounce/easy_debounce.dart';
import '../cubit/admin_cubit.dart';
import '../../../mentor/data/models/santri_model.dart';
import '../../../auth/data/models/user_model.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../widgets/add_user_form.dart';
import 'package:smartsantren/features/admin/presentation/widgets/admin_common_widgets.dart';
import 'package:smartsantren/core/widgets/solarium_toast.dart';
import '../widgets/santri_list_item.dart';

class RegisteredSantriManagementScreen extends StatefulWidget {
  const RegisteredSantriManagementScreen({super.key});

  @override
  State<RegisteredSantriManagementScreen> createState() =>
      _RegisteredSantriManagementScreenState();
}

class _RegisteredSantriManagementScreenState
    extends State<RegisteredSantriManagementScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const deepGreen = Color(0xFF1B5E20);
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        if (state is AdminLoading) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            body: Skeletonizer(
              enabled: true,
              child: _buildMainContent(
                context,
                _skeletonState(isDark, deepGreen),
                isDark,
                isDark ? Colors.greenAccent : deepGreen,
                isDesktop,
              ),
            ),
          );
        }

        if (state is AdminLoaded) {
          final accentColor = isDark ? Colors.greenAccent : deepGreen;

          return Scaffold(
            backgroundColor: Colors.transparent,
            body: Skeletonizer(
              enabled: false,
              child: _buildMainContent(
                context,
                state,
                isDark,
                accentColor,
                isDesktop,
              ),
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () => _showAddUserForm(context),
              backgroundColor: accentColor,
              shape: const CircleBorder(),
              elevation: 4,
              child: const Icon(Icons.add, color: Colors.white),
            ),
          );
        }

        return const Center(child: Text('Gagal memuat data'));
      },
    );
  }

  AdminLoaded _skeletonState(bool isDark, Color deepGreen) {
    return AdminLoaded(
      [],
      List.generate(
        10,
        (i) => SantriModel(
          id: 'S00$i',
          name: 'Loading Name Placeholder',
          photoUrl: '',
          progressList: [],
          history: [],
        ),
      ),
      [],
      isSearching: false,
    );
  }

  Widget _buildMainContent(
    BuildContext context,
    AdminLoaded state,
    bool isDark,
    Color accentColor,
    bool isDesktop,
  ) {
    return CustomScrollView(
      slivers: [
        _buildSliverAppBar(isDark, accentColor, isDesktop),
        SliverPersistentHeader(
          pinned: true,
          delegate: _SliverSearchDelegate(
            maxHeight: 180,
            minHeight: 180,
            child: ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  color:
                      isDark
                          ? const Color(0xFF1C1917).withValues(alpha: 0.8)
                          : const Color(0xFFFEF3C7).withValues(alpha: 0.8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 8,
                  ),
                  child: Column(
                    children: [
                      _buildSearchField(
                        context,
                        state,
                        isDark,
                        accentColor,
                        isDesktop,
                      ),
                      const SizedBox(height: 12),
                      _buildQuickFilters(context, state, isDark, accentColor),
                      const SizedBox(height: 12),
                      _buildSortToggleRow(context, state, isDark, accentColor),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        _buildSantriSliverList(context, state, isDark, accentColor, isDesktop),
      ],
    );
  }

  Widget _buildQuickFilters(
    BuildContext context,
    AdminLoaded state,
    bool isDark,
    Color accentColor,
  ) {
    return SizedBox(
      height: 32,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _filterChip(
            'Semua',
            state.mentorFilter == 'Semua' && state.selectedStatus == 'Semua',
            () {
              context.read<AdminCubit>().setMentorFilter('Semua');
              context.read<AdminCubit>().setStatusFilter('Semua');
            },
            accentColor,
            isDark,
          ),
          const SizedBox(width: 8),
          _filterChip(
            'Tanpa Mentor',
            state.mentorFilter == 'Tanpa Mentor',
            () => context.read<AdminCubit>().setMentorFilter('Tanpa Mentor'),
            accentColor,
            isDark,
          ),
          const SizedBox(width: 8),
          _filterChip(
            'Aktif',
            state.selectedStatus == 'Aktif',
            () => context.read<AdminCubit>().setStatusFilter('Aktif'),
            accentColor,
            isDark,
          ),
          const SizedBox(width: 8),
          _filterChip(
            'Nonaktif',
            state.selectedStatus == 'Nonaktif',
            () => context.read<AdminCubit>().setStatusFilter('Nonaktif'),
            accentColor,
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _filterChip(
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
      backgroundColor:
          isDark ? Colors.white12 : Colors.black.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      side: BorderSide.none,
    );
  }

  Widget _buildSliverAppBar(bool isDark, Color accentColor, bool isDesktop) {
    return SliverAppBar(
      expandedHeight: 120,
      backgroundColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        background: Padding(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Daftar Santri',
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
    );
  }

  Widget _buildSearchField(
    BuildContext context,
    AdminLoaded state,
    bool isDark,
    Color accentColor,
    bool isDesktop,
  ) {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'Cari Santri...',
        prefixIcon: const Icon(Icons.search, size: 20),
        filled: true,
        fillColor:
            isDark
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
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: isDark ? Colors.white12 : Colors.black12,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            color: isDark ? Colors.white12 : Colors.black12,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: accentColor, width: 1.5),
        ),
      ),
      onChanged: (v) {
        EasyDebounce.debounce(
          'admin-search-registered',
          const Duration(milliseconds: 500),
          () => context.read<AdminCubit>().searchUsersAndSantris(v),
        );
      },
    );
  }

  Widget _buildSortToggleRow(
    BuildContext context,
    AdminLoaded state,
    bool isDark,
    Color accentColor,
  ) {
    return Row(
      children: [
        Icon(Icons.sort_rounded, size: 16, color: accentColor),
        const SizedBox(width: 8),
        Text(
          'Urutan Nama:',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white60 : Colors.black54,
          ),
        ),
        const Spacer(),
        _buildSortToggle(context, state, accentColor),
      ],
    );
  }

  Widget _buildSortToggle(
    BuildContext context,
    AdminLoaded state,
    Color accentColor,
  ) {
    return GestureDetector(
      onTap: () => context.read<AdminCubit>().toggleSortOrder(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              state.sortAscending
                  ? Icons.sort_by_alpha
                  : Icons.sort_by_alpha_outlined,
              size: 14,
              color: accentColor,
            ),
            const SizedBox(width: 4),
            Text(
              state.sortAscending ? 'A → Z' : 'Z → A',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: accentColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSantriSliverList(
    BuildContext context,
    AdminLoaded state,
    bool isDark,
    Color accentColor,
    bool isDesktop,
  ) {
    final santris = state.santris;

    if (santris.isEmpty) {
      return SliverFillRemaining(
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

    return SliverPadding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 32 : 16,
        vertical: 8,
      ),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: isDesktop ? 6 : 3,
          mainAxisExtent: 68, // Compact height for grid
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          final s = santris[index];
          final baseDelay = 120;
          final perItemDelay = 24;

          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Duration(
              milliseconds: baseDelay + (index * perItemDelay),
            ),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, (1 - value) * 16),
                  child: child,
                ),
              );
            },
            child: SantriListItem(
              santri: s,
              isDark: isDark,
              accentColor: accentColor,
              isCompact: true,
              showAvatar: false,
              highlightQuery: _searchController.text,
              onEdit: () => _openSantriEdit(context, s, isDark, accentColor),
              onDelete: () => _confirmDeleteForTile(context, s),
              onTap: () => _openSantriDetail(
                context,
                s,
                isDark,
                accentColor,
                state,
              ),
            ),
          );
        }, childCount: santris.length),
      ),
    );
  }

  void _confirmDeleteForTile(BuildContext context, SantriModel s) {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text('Hapus "${s.name}"?'),
            content: const Text('Tindakan ini tidak dapat dibatalkan.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  context.read<AdminCubit>().deleteSantri(s.id);
                  HapticFeedback.mediumImpact();
                  SolariumToast.showSuccess(
                    context,
                    'Santri telah dihapus',
                    fromTop: true,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                ),
                child: const Text('Hapus'),
              ),
            ],
          ),
    );
  }

  void _openSantriDetail(
    BuildContext context,
    SantriModel s,
    bool isDark,
    Color accentColor,
    AdminLoaded state,
  ) {
    _showPersonaliaBottomSheet(context, s, isDark, accentColor, state);
  }

  void _openSantriEdit(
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

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder:
          (sheetCtx) => AdminEditSheet(
            name: s.name,
            accentColor: accentColor,
            isDark: isDark,
            fields: fields,
            onSave:
                (updated) => context.read<AdminCubit>().updateSantriPersonalia(
                  s.id,
                  updated,
                ),
          ),
    );
  }

  void _showPersonaliaBottomSheet(
    BuildContext context,
    SantriModel s,
    bool isDark,
    Color accentColor,
    AdminLoaded state,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder:
          (sheetCtx) => DraggableScrollableSheet(
            initialChildSize: 0.6,
            minChildSize: 0.4,
            maxChildSize: 0.9,
            builder: (scrollCtx, controller) {
              return Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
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
                              santri.photoUrl.isNotEmpty
                                  ? santri.photoUrl
                                  : null,
                          name: santri.name,
                          subtitle: 'Santri · Aktif',
                          subtitleColor: Colors.green,
                          initiallyExpanded: true,
                          mentorName:
                              state.allMentors
                                  .where((m) => m.id == santri.mentorId)
                                  .firstOrNull
                                  ?.name,
                          onSave:
                              (updated) => context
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

  void _showAddUserForm(
    BuildContext context, {
    UserRole initialRole = UserRole.santri,
  }) {
    showDialog(
      context: context,
      builder: (_) => AddUserFormDialog(initialRole: initialRole),
    );
  }
}

class _SliverSearchDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double maxHeight;
  final double minHeight;

  _SliverSearchDelegate({
    required this.child,
    this.maxHeight = 150,
    this.minHeight = 150,
  });

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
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
