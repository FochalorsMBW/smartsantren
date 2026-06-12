import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/widgets/solarium_card.dart';

class RekapBinaanDialog extends StatelessWidget {
  final bool isDark;
  final Color accentColor;

  const RekapBinaanDialog({
    super.key,
    required this.isDark,
    required this.accentColor,
  });

  static void show(BuildContext context, bool isDark, Color accentColor) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder:
          (context) =>
              RekapBinaanDialog(isDark: isDark, accentColor: accentColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: SolariumCard(
            padding: const EdgeInsets.all(24),
            enableBlur: true,
            blurSigma: 18,
            glassVariant: SolariumGlassVariant.modal,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.fact_check_rounded,
                          color: accentColor,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Ringkasan Binaan',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Ikhtisar catatan pendampingan yang bisa ditindaklanjuti.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: isDark ? Colors.white60 : Colors.black54,
                  ),
                ),
                const SizedBox(height: 24),

                _buildCategorySection(
                  'Kelengkapan Hafalan',
                  'Santri dengan target hafalan tercatat.',
                  [
                    _BinaanSummaryItem(
                      'Ahmad Syafiq',
                      'Target Juz 30',
                      accentColor,
                    ),
                    _BinaanSummaryItem(
                      'Fatimah Az-Zahra',
                      'Target Juz 29',
                      accentColor,
                    ),
                    _BinaanSummaryItem(
                      'Zaidan Ali',
                      'Target Juz 28',
                      accentColor,
                    ),
                  ],
                  isDark,
                ),

                const SizedBox(height: 16),
                _buildCategorySection(
                  'Kebutuhan Pendampingan',
                  'Catatan yang perlu dilengkapi mentor.',
                  [
                    _BinaanSummaryItem(
                      'Siti Aminah',
                      'Perlu catatan murajaah',
                      accentColor,
                    ),
                    _BinaanSummaryItem(
                      'Yusuf Mansur',
                      'Perlu jadwal tindak lanjut',
                      accentColor,
                    ),
                  ],
                  isDark,
                ),

                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Tutup',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySection(
    String title,
    String subtitle,
    List<_BinaanSummaryItem> items,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white70 : Colors.black87,
          ),
        ),
        Text(
          subtitle,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            color: isDark ? Colors.white38 : Colors.black38,
          ),
        ),
        const SizedBox(height: 12),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  item.name,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: item.badgeColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: item.badgeColor.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Text(
                    item.value,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: item.badgeColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BinaanSummaryItem {
  final String name;
  final String value;
  final Color badgeColor;

  _BinaanSummaryItem(this.name, this.value, this.badgeColor);
}
