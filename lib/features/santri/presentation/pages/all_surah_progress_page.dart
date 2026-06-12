import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/theme/app_colors.dart';
import 'package:smartsantren/core/theme/app_typography.dart';
import 'package:smartsantren/core/widgets/solarium_background.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';
import 'package:smartsantren/features/mentor/data/models/santri_model.dart';
import 'package:smartsantren/features/mentor/domain/entities/santri_extensions.dart';
import 'package:smartsantren/core/utils/quran_data.dart';

class AllSurahProgressPage extends StatefulWidget {
  final SantriModel santri;

  const AllSurahProgressPage({super.key, required this.santri});

  @override
  State<AllSurahProgressPage> createState() => _AllSurahProgressPageState();
}

class _AllSurahProgressPageState extends State<AllSurahProgressPage> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = theme.colorScheme.primary;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Hafalan ${widget.santri.name}',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
          ),
          backgroundColor: AppColors.glassPanel(isDark),
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
          foregroundColor: isDark ? Colors.white : Colors.black87,
          flexibleSpace: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(color: Colors.transparent),
            ),
          ),
          bottom: TabBar(
            indicatorColor: accentColor,
            labelColor: accentColor,
            unselectedLabelColor: Colors.grey,
            labelStyle: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.bold,
            ),
            tabs: const [
              Tab(text: 'Proses'),
              Tab(text: 'Tuntas'),
              Tab(text: 'Belum'),
            ],
          ),
        ),
        body: SolariumBackground(
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Search Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                  child: TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: AppTypography.bodyMedium(isDark: isDark),
                    decoration: InputDecoration(
                      hintText: 'Cari nama atau nomor surah...',
                      hintStyle: AppTypography.bodyMedium(
                        color: AppColors.textTertiary(isDark),
                      ),
                      prefixIcon: Icon(Icons.search, color: accentColor),
                      filled: true,
                      fillColor: AppColors.surfaceControl(isDark),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(
                          color: AppColors.borderSubtle(isDark),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(
                          color: AppColors.borderSubtle(isDark),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(color: accentColor, width: 1.4),
                      ),
                    ),
                  ),
                ),

                Expanded(
                  child: TabBarView(
                    children: [
                      _buildSurahList(
                        context,
                        1,
                        isDark,
                        accentColor,
                      ), // Proses
                      _buildSurahList(
                        context,
                        0,
                        isDark,
                        accentColor,
                      ), // Tuntas
                      _buildSurahList(context, 2, isDark, accentColor), // Belum
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSurahList(
    BuildContext context,
    int filterType, // 0: Tuntas, 1: Proses, 2: Belum
    bool isDark,
    Color accentColor,
  ) {
    // 1. Get all base surahs
    final allSurahs = QuranData.surahs;

    // 2. Filter by progress type
    final filteredByProgress =
        allSurahs.where((surah) {
          final progress = widget.santri.progressList.firstWhere(
            (p) => p.surahName.toLowerCase() == surah.name.toLowerCase(),
            orElse:
                () => SurahProgress(surahName: surah.name, completedAyahs: 0),
          );

          if (filterType == 0) {
            return progress.isCompleted;
          } else if (filterType == 1) {
            return progress.completedAyahs > 0 && !progress.isCompleted;
          } else {
            return progress.completedAyahs == 0;
          }
        }).toList();

    // 3. Filter by search query
    final finalSurahs =
        filteredByProgress.where((surah) {
          return surah.name.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ) ||
              surah.number.toString().contains(_searchQuery);
        }).toList();

    if (finalSurahs.isEmpty) {
      String emptyMessage;
      if (filterType == 0) {
        emptyMessage = 'Belum ada surah yang tuntas';
      } else if (filterType == 1) {
        emptyMessage = 'Belum ada hafalan berproses';
      } else {
        emptyMessage = 'Semua surah sudah tuntas atau berproses';
      }

      return Center(
        child: Text(
          emptyMessage,
          style: GoogleFonts.plusJakartaSans(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
      itemCount: finalSurahs.length,
      itemBuilder: (context, index) {
        final surah = finalSurahs[index];
        final progress = widget.santri.progressList.firstWhere(
          (p) => p.surahName.toLowerCase() == surah.name.toLowerCase(),
          orElse: () => SurahProgress(surahName: surah.name, completedAyahs: 0),
        );

        final isDone = progress.isCompleted;
        final displayProgress = progress.progress;
        final percent = (displayProgress * 100).toStringAsFixed(0);

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: SolariumCard(
            padding: const EdgeInsets.all(16),
            margin: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        surah.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      isDone
                          ? 'Selesai'
                          : '${progress.completedAyahs} / ${surah.numberOfAyahs} ayat',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color:
                            isDone
                                ? Colors.green
                                : (filterType == 1 ? accentColor : Colors.grey),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    return Container(
                      height: 20,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color:
                            isDark
                                ? Colors.white.withValues(alpha: 0.05)
                                : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Stack(
                        children: [
                          // Progress Fill
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 500),
                            width: constraints.maxWidth * displayProgress,
                            height: 20,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: _getProgressColors(displayProgress),
                              ),
                              borderRadius: BorderRadius.circular(10),
                              boxShadow:
                                  filterType != 2
                                      ? [
                                        BoxShadow(
                                          color: (isDone
                                                  ? Colors.green
                                                  : Colors.orange)
                                              .withValues(alpha: 0.3),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                      : null,
                            ),
                            child: Stack(
                              children: [
                                // Liquid Gloss Overlay for Progress Bar
                                Positioned.fill(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.white.withValues(alpha: 0.3),
                                          Colors.transparent,
                                          Colors.black.withValues(alpha: 0.1),
                                        ],
                                        stops: const [0.0, 0.4, 1.0],
                                      ),
                                    ),
                                  ),
                                ),
                                Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 8),
                                  child:
                                      displayProgress > 0.15
                                          ? Text(
                                            '$percent%',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          )
                                          : null,
                                ),
                              ],
                            ),
                          ),
                          // Small percentage outside if progress is too low
                          if (displayProgress <= 0.15 && displayProgress > 0)
                            Positioned(
                              left:
                                  (constraints.maxWidth * displayProgress) + 6,
                              top: 0,
                              bottom: 0,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '$percent%',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color:
                                        isDark
                                            ? Colors.white70
                                            : Colors.black54,
                                  ),
                                ),
                              ),
                            ),
                          // 0% case
                          if (displayProgress == 0)
                            const Center(
                              child: Text(
                                '0%',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Color> _getProgressColors(double progress) {
    if (progress >= 1.0) {
      return [
        Colors.red,
        Colors.orange,
        Colors.yellow,
        Colors.green,
        Colors.green,
        const Color(0xFF4B0082), // Indigo
        const Color(0xFF9400D3), // Violet
      ];
    }
    if (progress > 0.75) {
      return [Colors.green.shade400, Colors.green.shade700];
    }
    if (progress > 0.5) {
      return [const Color(0xFF4B0082), Colors.indigo.shade400]; // Nila/Indigo
    }
    if (progress > 0.2) {
      return [Colors.yellow.shade400, Colors.yellow.shade700];
    }
    if (progress > 0) {
      return [Colors.red.shade400, Colors.red.shade700];
    }
    return [Colors.grey.shade400, Colors.grey.shade600];
  }
}
