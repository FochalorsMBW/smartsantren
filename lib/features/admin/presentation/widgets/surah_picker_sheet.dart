import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/utils/quran_data.dart';

class SurahPickerSheet extends StatefulWidget {
  final String initialValue;
  final ValueChanged<String> onSelected;
  final Color accentColor;
  final bool isDark;

  const SurahPickerSheet({
    super.key,
    required this.initialValue,
    required this.onSelected,
    required this.accentColor,
    required this.isDark,
  });

  @override
  State<SurahPickerSheet> createState() => _SurahPickerSheetState();
}

class _SurahPickerSheetState extends State<SurahPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Map<int, List<Surah>> _getGroupedSurahs() {
    final filtered =
        QuranData.surahs.where((s) {
          final query = _searchQuery.toLowerCase();
          return s.name.toLowerCase().contains(query) ||
              s.number.toString().contains(query);
        }).toList();

    final Map<int, List<Surah>> groups = {};
    for (var s in filtered) {
      if (!groups.containsKey(s.juz)) {
        groups[s.juz] = [];
      }
      groups[s.juz]!.add(s);
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _getGroupedSurahs();
    final sortedJuz = grouped.keys.toList()..sort();

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Drag Handle
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pilih Surah Target',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: widget.isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      Text(
                        'Cari berdasarkan nama atau nomor surah',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.grey.withValues(alpha: 0.1),
                  ),
                ),
              ],
            ),
          ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              decoration: BoxDecoration(
                color:
                    widget.isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.grey.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color:
                      widget.isDark
                          ? Colors.white.withValues(alpha: 0.1)
                          : Colors.black.withValues(alpha: 0.1),
                ),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val),
                style: GoogleFonts.plusJakartaSans(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Cari surah...',
                  hintStyle: GoogleFonts.plusJakartaSans(color: Colors.grey),
                  prefixIcon: Icon(Icons.search, color: widget.accentColor),
                  suffixIcon:
                      _searchQuery.isNotEmpty
                          ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                          : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // List
          Expanded(
            child:
                grouped.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 8,
                      ),
                      itemCount: sortedJuz.length + 1, // +1 for "None" option
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          if (_searchQuery.isNotEmpty &&
                              !"Belum Ada Target".toLowerCase().contains(
                                _searchQuery.toLowerCase(),
                              )) {
                            return const SizedBox.shrink();
                          }
                          return _buildNoneOption();
                        }

                        final juz = sortedJuz[index - 1];
                        final surahsInJuz = grouped[juz]!;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                children: [
                                  Text(
                                    'JUZ $juz',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      letterSpacing: 1.2,
                                      fontWeight: FontWeight.w700,
                                      color: widget.accentColor.withValues(
                                        alpha: 0.7,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Divider(
                                      color: widget.accentColor.withValues(
                                        alpha: 0.1,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ...surahsInJuz.map((s) => _buildSurahTile(s)),
                          ],
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoneOption() {
    final isSelected = widget.initialValue == '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {
          widget.onSelected('');
          Navigator.pop(context);
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? widget.accentColor.withValues(alpha: 0.1)
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? widget.accentColor : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.block, size: 18, color: Colors.grey),
              ),
              const SizedBox(width: 16),
              Text(
                'Belum Ada Target',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color:
                      isSelected
                          ? widget.accentColor
                          : (widget.isDark ? Colors.white : Colors.black),
                ),
              ),
              const Spacer(),
              if (isSelected)
                Icon(Icons.check_circle, color: widget.accentColor, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSurahTile(Surah s) {
    final isSelected = widget.initialValue == s.name;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {
          widget.onSelected(s.name);
          Navigator.pop(context);
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? widget.accentColor.withValues(alpha: 0.1)
                    : (widget.isDark
                        ? Colors.white.withValues(alpha: 0.02)
                        : Colors.grey.withValues(alpha: 0.02)),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? widget.accentColor : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              // Surah Number with custom background
              Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.star,
                    size: 40,
                    color:
                        isSelected
                            ? widget.accentColor.withValues(alpha: 0.2)
                            : Colors.grey.withValues(alpha: 0.1),
                  ),
                  Text(
                    s.number.toString(),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: isSelected ? widget.accentColor : Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              // Surah Name & Ayahs
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.name,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color:
                            isSelected
                                ? widget.accentColor
                                : (widget.isDark ? Colors.white : Colors.black),
                      ),
                    ),
                    Text(
                      '${s.numberOfAyahs} Ayat',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle, color: widget.accentColor, size: 22),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Colors.grey.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Surah tidak ditemukan',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Coba masukan kata kunci lain',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: Colors.grey.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}
