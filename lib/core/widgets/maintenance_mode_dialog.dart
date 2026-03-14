import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'solarium_card.dart';

class MaintenanceModeDialog extends StatelessWidget {
  final bool isActivating;
  final VoidCallback onConfirm;

  const MaintenanceModeDialog({
    Key? key,
    required this.isActivating,
    required this.onConfirm,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SolariumCard(
          padding: const EdgeInsets.all(28),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon Header
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: (isActivating ? Colors.amber : Colors.green)
                        .withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isActivating
                        ? Icons.construction_rounded
                        : Icons.check_circle_outline_rounded,
                    color: isActivating ? Colors.amber : Colors.greenAccent,
                    size: 36,
                  ),
                ),
                const SizedBox(height: 24),

                // Title
                Text(
                  isActivating
                      ? 'Aktifkan Mode Perawatan?'
                      : 'Matikan Mode Perawatan?',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),

                // Subtitle / Consequences
                if (isActivating) ...[
                  _buildConsequenceItem(
                    Icons.block_flipped,
                    'Akses Santri & Mentor akan dibatasi sementara.',
                    isDark,
                  ),
                  const SizedBox(height: 12),
                  _buildConsequenceItem(
                    Icons.dashboard_customize_rounded,
                    'Status sistem di Dashboard Admin berubah menjadi "Maintenance".',
                    isDark,
                  ),
                  const SizedBox(height: 12),
                  _buildConsequenceItem(
                    Icons.security_rounded,
                    'Keamanan data tetap terjaga selama proses pemeliharaan.',
                    isDark,
                  ),
                ] else
                  Text(
                    'Sistem akan kembali normal dan seluruh pengguna dapat mengakses fitur SmartSantren kembali.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: isDark ? Colors.white70 : Colors.black54,
                      height: 1.6,
                    ),
                  ),

                const SizedBox(height: 36),

                // Actions
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          'Batal',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                            color: Colors.grey,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          onConfirm();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              isActivating ? Colors.amber : Colors.greenAccent,
                          foregroundColor:
                              isActivating ? Colors.black87 : Colors.black87,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          isActivating ? 'Ya, Aktifkan' : 'Ya, Matikan',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConsequenceItem(IconData icon, String text, bool isDark) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: isDark ? Colors.white38 : Colors.black38,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: isDark ? Colors.white70 : Colors.black87,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
