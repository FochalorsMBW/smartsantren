import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/widgets/solarium_card.dart';
import '../../../mentor/data/models/santri_model.dart';

class SantriSholatDialog extends StatefulWidget {
  final SantriModel santri;

  const SantriSholatDialog({Key? key, required this.santri}) : super(key: key);

  @override
  State<SantriSholatDialog> createState() => _SantriSholatDialogState();
}

class _SantriSholatDialogState extends State<SantriSholatDialog> {
  bool _isDhuha = false;
  bool _isTahajjud = false;
  bool _isWitir = false;
  bool _isRawatib = false;

  void _submit() {
    // In a real app, you would create a DTO or model to save these values
    // Here we'll return a map of the boolean states.
    final result = {
      'Dhuha': _isDhuha,
      'Tahajjud': _isTahajjud,
      'Witir': _isWitir,
      'Rawatib': _isRawatib,
    };
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = const Color(0xFF1B5E20);
    final accentColor = isDark ? Colors.greenAccent : primaryColor;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: SolariumCard(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.star, color: accentColor),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Lapor Sholat Sunnah',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Catat amal yaumi sholat sunnah kamu hari ini. Kejujuran adalah jalan menuju ketakwaan.',
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 24),

              // Checklist
              _buildSunnahTile(
                'Sholat Dhuha',
                'Min. 2 Rakaat waktu pagi',
                Icons.wb_sunny,
                Colors.orange,
                _isDhuha,
                (val) => setState(() => _isDhuha = val ?? false),
                isDark,
              ),
              const SizedBox(height: 12),
              _buildSunnahTile(
                'Sholat Tahajjud',
                'Min. 2 Rakaat sepertiga malam',
                Icons.nights_stay,
                Colors.indigo,
                _isTahajjud,
                (val) => setState(() => _isTahajjud = val ?? false),
                isDark,
              ),
              const SizedBox(height: 12),
              _buildSunnahTile(
                'Sholat Witir',
                'Ganjil sebagai penutup malam',
                Icons.bedtime,
                Colors.deepPurple,
                _isWitir,
                (val) => setState(() => _isWitir = val ?? false),
                isDark,
              ),
              const SizedBox(height: 12),
              _buildSunnahTile(
                'Sholat Rawatib',
                'Qabliyah / Ba\'diyah',
                Icons.sync,
                Colors.teal,
                _isRawatib,
                (val) => setState(() => _isRawatib = val ?? false),
                isDark,
              ),
              const SizedBox(height: 32),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Batal',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.grey,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentColor,
                        foregroundColor: isDark ? Colors.black : Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Simpan Laporan',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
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
    );
  }

  Widget _buildSunnahTile(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    bool value,
    ValueChanged<bool?> onChanged,
    bool isDark,
  ) {
    return Container(
      decoration: BoxDecoration(
        color:
            isDark
                ? Colors.white.withOpacity(0.03)
                : Colors.grey.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              value
                  ? color.withOpacity(0.5)
                  : isDark
                  ? Colors.white12
                  : Colors.grey.shade200,
          width: value ? 1.5 : 1,
        ),
      ),
      child: CheckboxListTile(
        value: value,
        onChanged: onChanged,
        activeColor: color,
        checkColor: Colors.white,
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.plusJakartaSans(color: Colors.grey, fontSize: 12),
        ),
        secondary: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        checkboxShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }
}
