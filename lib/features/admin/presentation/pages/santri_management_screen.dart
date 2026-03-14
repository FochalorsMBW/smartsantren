import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../cubit/admin_cubit.dart';
import '../../../mentor/data/models/santri_model.dart';
import '../../../../core/widgets/solarium_card.dart';
import '../widgets/santri_list_item.dart';
import '../../../../core/widgets/solarium_toast.dart';
import '../../../../core/widgets/solarium_destructive_dialog.dart';
import 'package:smartsantren/features/admin/presentation/widgets/admin_common_widgets.dart';

class SantriManagementScreen extends StatefulWidget {
  const SantriManagementScreen({super.key});

  @override
  State<SantriManagementScreen> createState() => _SantriManagementScreenState();
}

class _SantriManagementScreenState extends State<SantriManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const deepGreen = Color(0xFF1B5E20);
    final accentColor = isDark ? Colors.greenAccent : deepGreen;

    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        if (state is AdminLoading) {
          return Center(child: CircularProgressIndicator(color: accentColor));
        }

        if (state is AdminLoaded) {
          return Column(
            children: [
              _buildHeader(context, isDark, accentColor),
              _buildSearchBar(context, isDark, accentColor),
              Expanded(
                child: _buildGroupedList(context, state, isDark, accentColor),
              ),
            ],
          );
        }

        return Center(
          child: Text(
            'Gagal memuat data',
            style: GoogleFonts.plusJakartaSans(
              color: isDark ? Colors.white70 : Colors.black54,
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark, Color accentColor) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Manajemen Santri',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              Text(
                'Kelola pembimbing dan data santri',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: isDark ? Colors.white60 : Colors.black45,
                ),
              ),
            ],
          ),
          // Removed Add Button as requested
        ],
      ),
    );
  }


  Widget _buildSearchBar(BuildContext context, bool isDark, Color accentColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: TextField(
        controller: _searchController,
        onChanged: (val) {
          setState(() => _searchQuery = val.toLowerCase());
        },
        style: GoogleFonts.plusJakartaSans(
          color: isDark ? Colors.white : Colors.black87,
          fontSize: 14,
        ),
        decoration: InputDecoration(
          hintText: 'Cari nama santri...',
          hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.black38),
          prefixIcon: Icon(
            Icons.search,
            color: isDark ? Colors.white38 : Colors.black38,
            size: 20,
          ),
          filled: true,
          fillColor:
              isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.black.withValues(alpha: 0.03),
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
      ),
    );
  }

  Widget _buildGroupedList(
    BuildContext context,
    AdminLoaded state,
    bool isDark,
    Color accentColor,
  ) {
    final mentors = state.allMentors;
    final filteredSantris =
        state.santris.where((s) {
          return s.name.toLowerCase().contains(_searchQuery);
        }).toList();

    // Sort by ID for a more organized action center view
    filteredSantris.sort((a, b) => a.id.compareTo(b.id));

    Map<String?, List<SantriModel>> grouped = {};
    for (var m in mentors) {
      grouped[m.id] = [];
    }
    grouped[null] = [];

    for (var s in filteredSantris) {
      if (grouped.containsKey(s.mentorId)) {
        grouped[s.mentorId]!.add(s);
      } else {
        grouped[null]!.add(s);
      }
    }

    List<String?> displayGroupIds =
        grouped.keys.where((id) {
          if (_searchQuery.isNotEmpty) {
            return grouped[id]!.isNotEmpty;
          }
          return true;
        }).toList();

    displayGroupIds.sort((a, b) {
      if (a == null) return 1;
      if (b == null) return -1;
      final m1 = mentors.firstWhere((m) => m.id == a);
      final m2 = mentors.firstWhere((m) => m.id == b);
      return m1.name.compareTo(m2.name);
    });

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      itemCount: displayGroupIds.length,
      itemBuilder: (context, index) {
        final groupId = displayGroupIds[index];
        final groupSantris = grouped[groupId]!;

        if (groupId == null) {
          return _buildMentorExpansionTile(
            context,
            'Belum Ada Pembimbing',
            groupSantris,
            isDark,
            accentColor,
            isUnassigned: true,
          );
        }

        final mentor = mentors.firstWhere((m) => m.id == groupId);
        return _buildMentorExpansionTile(
          context,
          mentor.name,
          groupSantris,
          isDark,
          accentColor,
        );
      },
    );
  }

  Widget _buildMentorExpansionTile(
    BuildContext context,
    String title,
    List<SantriModel> santris,
    bool isDark,
    Color accentColor, {
    bool isUnassigned = false,
  }) {
    final groupColor = isUnassigned ? Colors.redAccent : accentColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color:
            isDark
                ? Colors.white.withValues(alpha: 0.03)
                : Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.black.withValues(alpha: 0.03),
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          collapsedShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: groupColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isUnassigned ? Icons.person_off_outlined : Icons.person_outline,
              color: groupColor,
              size: 20,
            ),
          ),
          title: Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              color: isDark ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: groupColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${santris.length} Santri',
              style: GoogleFonts.plusJakartaSans(
                color: groupColor,
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
          ),
          children: [
            if (santris.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Tidak ada santri',
                  style: GoogleFonts.plusJakartaSans(
                    color: isDark ? Colors.white38 : Colors.black38,
                    fontSize: 13,
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, // 3 Columns on mobile is most efficient
                    mainAxisExtent: 44, // Ultra compact height
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: santris.length,
                  itemBuilder: (context, index) {
                    return _buildSantriTile(
                      context,
                      santris[index],
                      index,
                      isDark,
                      accentColor,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSantriTile(
    BuildContext context,
    SantriModel santri,
    int index,
    bool isDark,
    Color accentColor,
  ) {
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
        santri: santri,
        isDark: isDark,
        accentColor: accentColor,
        isCompact: true,
        showAvatar: false,
        highlightQuery: _searchQuery,
        onEdit: () => _openSantriEdit(context, santri, isDark, accentColor),
        onDelete: () {
          SolariumDestructiveDialog.show(
            context,
            title: 'Hapus "${santri.name}"?',
            content: 'Tindakan ini tidak dapat dibatalkan.',
            onConfirm: () {
              context.read<AdminCubit>().deleteSantri(santri.id);
              HapticFeedback.mediumImpact();
              SolariumToast.showSuccess(
                context,
                'Santri telah dihapus',
                fromTop: true,
              );
            },
          );
        },
        onTap: () => _showTransferMentorSheet(context, santri),
      ),
    );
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


  void _showTransferMentorSheet(BuildContext context, SantriModel santri) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      enableDrag: false,
      builder: (_) {
        return _TransferMentorSheet(santri: santri);
      },
    );
  }

}

class _TransferMentorSheet extends StatefulWidget {
  final SantriModel santri;
  const _TransferMentorSheet({required this.santri});

  @override
  State<_TransferMentorSheet> createState() => _TransferMentorSheetState();
}

class _TransferMentorSheetState extends State<_TransferMentorSheet> {
  String _searchQuery = '';
  String _genderFilter = 'Semua';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const deepGreen = Color(0xFF1B5E20);
    final accentColor = isDark ? Colors.greenAccent : deepGreen;

    return SolariumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(24),
      borderRadius: 30,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Transfer Mentor',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pilih pembimbing untuk ${widget.santri.name}',
                    style: GoogleFonts.plusJakartaSans(
                      color: isDark ? Colors.white60 : Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(
                  Icons.close_rounded,
                  color: isDark ? Colors.white38 : Colors.black38,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // --- Smart Search Bar ---
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color:
                  isDark
                      ? Colors.white.withValues(alpha: 0.03)
                      : Colors.black.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color:
                    isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.black.withValues(alpha: 0.05),
              ),
            ),
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              style: GoogleFonts.plusJakartaSans(fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Cari nama mentor...',
                hintStyle: GoogleFonts.plusJakartaSans(
                  color:
                      isDark
                          ? Colors.white.withValues(alpha: 0.24)
                          : Colors.black.withValues(alpha: 0.24),
                  fontSize: 14,
                ),
                border: InputBorder.none,
                icon: Icon(
                  Icons.search_rounded,
                  size: 18,
                  color: accentColor.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // --- Filter Chips ---
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('Semua', Icons.grid_view_rounded, accentColor),
                _buildFilterChip('Ustadz', Icons.male_rounded, accentColor),
                _buildFilterChip('Ustadzah', Icons.female_rounded, accentColor),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // --- Mentor List ---
          BlocBuilder<AdminCubit, AdminState>(
            builder: (context, state) {
              if (state is AdminLoaded) {
                final mentors = state.allMentors.where((m) {
                  final matchesSearch = m.name.toLowerCase().contains(
                    _searchQuery.toLowerCase(),
                  );
                  final gender = m.personalia['gender'];
                  bool matchesGender = true;
                  if (_genderFilter == 'Ustadz') matchesGender = gender == 'L';
                  if (_genderFilter == 'Ustadzah')
                    matchesGender = gender == 'P';

                  return matchesSearch && matchesGender;
                }).toList();

                if (mentors.isEmpty && _searchQuery.isNotEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Column(
                        children: [
                          Icon(
                            Icons.person_search_rounded,
                            size: 48,
                            color:
                                isDark
                                    ? Colors.white.withValues(alpha: 0.1)
                                    : Colors.black.withValues(alpha: 0.1),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Mentor tidak ditemukan',
                            style: GoogleFonts.plusJakartaSans(
                              color:
                                  isDark
                                      ? Colors.white.withValues(alpha: 0.24)
                                      : Colors.black.withValues(alpha: 0.24),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight:
                        MediaQueryData.fromView(View.of(context)).size.height *
                        0.4,
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: mentors.length + (_searchQuery.isEmpty ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (_searchQuery.isEmpty && index == mentors.length) {
                        return _buildMentorOption(
                          context,
                          'Lepas Pembinaan',
                          null,
                          0,
                          widget.santri.mentorId == null,
                          isDark,
                          accentColor,
                          isDestructive: true,
                        );
                      }
                      final m = mentors[index];
                      final loadCount =
                          state.santris
                              .where((s) => s.mentorId == m.id)
                              .length;

                      return _buildMentorOption(
                        context,
                        m.name,
                        m.id,
                        loadCount,
                        widget.santri.mentorId == m.id,
                        isDark,
                        accentColor,
                      );
                    },
                  ),
                );
              }
              return const SizedBox();
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, IconData icon, Color accentColor) {
    final isSelected = _genderFilter == label;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color:
                isSelected
                    ? Colors.white
                    : (isDark ? Colors.white70 : Colors.black87),
          ),
        ),
        avatar: Icon(
          icon,
          size: 14,
          color:
              isSelected
                  ? Colors.white
                  : (isDark ? Colors.white38 : Colors.black38),
        ),
        selected: isSelected,
        onSelected: (v) => setState(() => _genderFilter = label),
        backgroundColor: Colors.transparent,
        selectedColor: accentColor,
        checkmarkColor: Colors.white,
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color:
                isSelected
                    ? accentColor
                    : (isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : Colors.black.withValues(alpha: 0.1)),
          ),
        ),
      ),
    );
  }

  Widget _buildMentorOption(
    BuildContext context,
    String name,
    String? mentorId,
    int loadCount,
    bool isSelected,
    bool isDark,
    Color accentColor, {
    bool isDestructive = false,
  }) {
    final optionColor =
        isSelected
            ? accentColor
            : (isDestructive
                ? Colors.redAccent
                : (isDark ? Colors.white38 : Colors.black38));

    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: InkWell(
        onTap: () {
          final cubit = context.read<AdminCubit>();
          cubit.assignSantri(widget.santri.id, mentorId);
          HapticFeedback.mediumImpact();
          SolariumToast.showSuccess(
            context,
            'Mentor berhasil dipindahkan',
            fromTop: true,
          );
          Navigator.pop(context);
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? accentColor.withValues(alpha: 0.08)
                    : (isDark
                        ? Colors.white.withValues(alpha: 0.02)
                        : Colors.black.withValues(alpha: 0.02)),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color:
                  isSelected
                      ? accentColor.withValues(alpha: 0.2)
                      : (isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : Colors.black.withValues(alpha: 0.05)),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: optionColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isSelected ? Icons.check_rounded : Icons.person_rounded,
                  color: optionColor,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.plusJakartaSans(
                        color:
                            isDestructive
                                ? Colors.redAccent
                                : (isDark ? Colors.white : Colors.black87),
                        fontWeight:
                            isSelected ? FontWeight.w800 : FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    if (!isDestructive)
                      Text(
                        '$loadCount Santri sedang dibina',
                        style: GoogleFonts.plusJakartaSans(
                          color:
                              isDark
                                  ? Colors.white.withValues(alpha: 0.24)
                                  : Colors.black.withValues(alpha: 0.24),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(Icons.verified_rounded, color: accentColor, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
