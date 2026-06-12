import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/solarium_card.dart';
import '../../../mentor/data/models/santri_model.dart';
import '../../../mentor/domain/entities/santri_extensions.dart';

class SantriSholatDialog extends StatefulWidget {
  final SantriModel santri;
  final String trackingType;

  const SantriSholatDialog({
    super.key,
    required this.santri,
    this.trackingType = SholatRecord.trackingTypeWajib,
  });

  @override
  State<SantriSholatDialog> createState() => _SantriSholatDialogState();
}

class _SantriSholatDialogState extends State<SantriSholatDialog> {
  bool _isSubuh = false;
  bool _isDzuhur = false;
  bool _isAshar = false;
  bool _isMaghrib = false;
  bool _isIsya = false;
  bool _isDhuha = false;
  bool _isTahajjud = false;
  bool _isWitir = false;
  bool _isRawatib = false;

  bool get _isWajib => widget.trackingType == SholatRecord.trackingTypeWajib;

  @override
  void initState() {
    super.initState();
    final todayRecord = widget.santri.sholatRecordForDate(
      DateTime.now(),
      trackingType: widget.trackingType,
    );
    if (todayRecord == null) return;

    _isSubuh = todayRecord.isSubuh;
    _isDzuhur = todayRecord.isDzuhur;
    _isAshar = todayRecord.isAshar;
    _isMaghrib = todayRecord.isMaghrib;
    _isIsya = todayRecord.isIsya;
    _isDhuha = todayRecord.isDhuha;
    _isTahajjud = todayRecord.isTahajjud;
    _isWitir = todayRecord.isWitir;
    _isRawatib = todayRecord.isRawatib;
  }

  void _submit() {
    final result =
        _isWajib
            ? SholatRecord(
              date: DateTime.now(),
              trackingType: SholatRecord.trackingTypeWajib,
              isSubuh: _isSubuh,
              isDzuhur: _isDzuhur,
              isAshar: _isAshar,
              isMaghrib: _isMaghrib,
              isIsya: _isIsya,
            )
            : SholatRecord.sunnah(
              date: DateTime.now(),
              isDhuha: _isDhuha,
              isTahajjud: _isTahajjud,
              isWitir: _isWitir,
              isRawatib: _isRawatib,
            );
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = theme.colorScheme.primary;
    final title = _isWajib ? 'Catat Sholat Wajib' : 'Lapor Sholat Sunnah';
    final subtitle =
        _isWajib
            ? 'Catat keterisian Subuh hingga Isya santri hari ini.'
            : 'Catat keterisian laporan sholat sunnah santri hari ini.';
    final checklistItems =
        _isWajib
            ? [
              _SholatChecklistItem(
                title: 'Subuh',
                subtitle: 'Sholat wajib waktu Subuh',
                icon: Icons.wb_twilight_rounded,
                value: _isSubuh,
                onChanged: (val) => setState(() => _isSubuh = val ?? false),
              ),
              _SholatChecklistItem(
                title: 'Dzuhur',
                subtitle: 'Sholat wajib waktu Dzuhur',
                icon: Icons.wb_sunny_rounded,
                value: _isDzuhur,
                onChanged: (val) => setState(() => _isDzuhur = val ?? false),
              ),
              _SholatChecklistItem(
                title: 'Ashar',
                subtitle: 'Sholat wajib waktu Ashar',
                icon: Icons.sunny_snowing,
                value: _isAshar,
                onChanged: (val) => setState(() => _isAshar = val ?? false),
              ),
              _SholatChecklistItem(
                title: 'Maghrib',
                subtitle: 'Sholat wajib waktu Maghrib',
                icon: Icons.nights_stay_outlined,
                value: _isMaghrib,
                onChanged: (val) => setState(() => _isMaghrib = val ?? false),
              ),
              _SholatChecklistItem(
                title: 'Isya',
                subtitle: 'Sholat wajib waktu Isya',
                icon: Icons.bedtime_rounded,
                value: _isIsya,
                onChanged: (val) => setState(() => _isIsya = val ?? false),
              ),
            ]
            : [
              _SholatChecklistItem(
                title: 'Sholat Dhuha',
                subtitle: 'Min. 2 Rakaat waktu pagi',
                icon: Icons.wb_sunny,
                value: _isDhuha,
                onChanged: (val) => setState(() => _isDhuha = val ?? false),
              ),
              _SholatChecklistItem(
                title: 'Sholat Tahajjud',
                subtitle: 'Min. 2 Rakaat sepertiga malam',
                icon: Icons.nights_stay,
                value: _isTahajjud,
                onChanged: (val) => setState(() => _isTahajjud = val ?? false),
              ),
              _SholatChecklistItem(
                title: 'Sholat Witir',
                subtitle: 'Ganjil sebagai penutup malam',
                icon: Icons.bedtime,
                value: _isWitir,
                onChanged: (val) => setState(() => _isWitir = val ?? false),
              ),
              _SholatChecklistItem(
                title: 'Sholat Rawatib',
                subtitle: 'Qabliyah / Ba\'diyah',
                icon: Icons.sync,
                value: _isRawatib,
                onChanged: (val) => setState(() => _isRawatib = val ?? false),
              ),
            ];

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: MediaQuery.sizeOf(context).height * 0.86,
        ),
        child: SolariumCard(
          padding: const EdgeInsets.all(24),
          margin: EdgeInsets.zero,
          borderRadius: 28,
          glassVariant: SolariumGlassVariant.modal,
          enableBlur: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isWajib ? Icons.mosque_rounded : Icons.star_rounded,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      title,
                      style: AppTypography.titleMedium(isDark: isDark),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(subtitle, style: AppTypography.bodySmall(isDark: isDark)),
              const SizedBox(height: 24),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      for (var i = 0; i < checklistItems.length; i++) ...[
                        if (i > 0) const SizedBox(height: 12),
                        _buildChecklistTile(
                          checklistItems[i],
                          accentColor,
                          isDark,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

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
                          color: AppColors.textSecondary(isDark),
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
                        foregroundColor: AppColors.onAccent(accentColor),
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

  Widget _buildChecklistTile(
    _SholatChecklistItem item,
    Color color,
    bool isDark,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceControl(isDark),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              item.value
                  ? color.withValues(alpha: 0.5)
                  : AppColors.borderSubtle(isDark),
          width: item.value ? 1.5 : 1,
        ),
      ),
      child: CheckboxListTile(
        value: item.value,
        onChanged: item.onChanged,
        activeColor: color,
        checkColor: Colors.white,
        dense: true,
        visualDensity: VisualDensity.compact,
        title: Text(
          item.title,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: AppColors.textPrimary(isDark),
          ),
        ),
        subtitle: Text(
          item.subtitle,
          style: GoogleFonts.plusJakartaSans(
            color: AppColors.textSecondary(isDark),
            fontSize: 12,
          ),
        ),
        secondary: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(item.icon, color: color, size: 20),
        ),
        checkboxShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      ),
    );
  }
}

class _SholatChecklistItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool value;
  final ValueChanged<bool?> onChanged;

  const _SholatChecklistItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.onChanged,
  });
}
