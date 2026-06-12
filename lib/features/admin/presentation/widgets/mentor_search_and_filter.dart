import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:smartsantren/core/theme/app_colors.dart';
import '../cubit/admin_cubit.dart';

class MentorSearchAndFilter extends StatelessWidget {
  final AdminLoaded state;
  final bool isDark;
  final Color accentColor;
  final bool isDesktop;
  final TextEditingController searchController;

  const MentorSearchAndFilter({
    super.key,
    required this.state,
    required this.isDark,
    required this.accentColor,
    required this.isDesktop,
    required this.searchController,
  });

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
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: isDark ? Colors.white : Colors.black87,
          ),
          decoration: InputDecoration(
            hintText: 'Cari nama mentor…',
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
              'admin-mentor-search',
              const Duration(milliseconds: 400),
              () => context.read<AdminCubit>().searchUsersAndSantris(v),
            );
          },
        ),
        const SizedBox(height: 12),

        // ── Sort + Filter Row ──
        Row(
          children: [
            // Sort control (takes remaining space)
            Expanded(child: _buildSortControl(context)),
            const SizedBox(width: 8),
            // Filter button
            _buildFilterButton(context),
          ],
        ),
      ],
    );
  }

  Widget _buildSortControl(BuildContext context) {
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
            children: [
              Icon(Icons.swap_vert_rounded, size: 16, color: accentColor),
              const SizedBox(width: 8),
              Text(
                'Urut:',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white54 : Colors.black45,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                state.sortAscending ? 'A → Z' : 'Z → A',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: accentColor,
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_up_rounded,
                size: 14,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterButton(BuildContext context) {
    final hasActiveFilter = state.selectedGender != 'Semua';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showFilterSheet(context),
        borderRadius: BorderRadius.circular(12),
        child: Container(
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
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.filter_list_rounded, size: 16, color: accentColor),
              const SizedBox(width: 6),
              Text(
                'Filter',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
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

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filter Mentor',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close_rounded),
                    color: isDark ? Colors.white38 : Colors.black38,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Jenis Kelamin',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white54 : Colors.black54,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _filterOption(
                    ctx,
                    'Semua',
                    state.selectedGender == 'Semua',
                    () {
                      context.read<AdminCubit>().setGenderFilter('Semua');
                    },
                  ),
                  _filterOption(
                    ctx,
                    'Laki-laki',
                    state.selectedGender == 'Laki-laki',
                    () {
                      context.read<AdminCubit>().setGenderFilter('Laki-laki');
                    },
                  ),
                  _filterOption(
                    ctx,
                    'Perempuan',
                    state.selectedGender == 'Perempuan',
                    () {
                      context.read<AdminCubit>().setGenderFilter('Perempuan');
                    },
                  ),
                ],
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    'Tampilkan Hasil',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _filterOption(
    BuildContext context,
    String label,
    bool isSelected,
    VoidCallback onSelected,
  ) {
    return InkWell(
      onTap: () {
        onSelected();
        // Feedback visual segera sebelum pop opsional,
        // tapi Bloc akan merebuild sheet karena state berubah.
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? accentColor : AppColors.surfaceControl(isDark),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color:
                isSelected
                    ? accentColor
                    : (isDark ? Colors.white10 : Colors.black12),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color:
                isSelected
                    ? Colors.white
                    : (isDark ? Colors.white70 : Colors.black54),
          ),
        ),
      ),
    );
  }
}
