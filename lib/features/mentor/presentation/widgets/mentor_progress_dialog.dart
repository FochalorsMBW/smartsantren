import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/quran_data.dart';
import '../../data/models/santri_model.dart';
import '../../../../core/widgets/solarium_card.dart';
import '../../../../core/widgets/solarium_input.dart';

class MentorProgressDialog extends StatefulWidget {
  final SantriModel santri;

  const MentorProgressDialog({super.key, required this.santri});

  @override
  State<MentorProgressDialog> createState() => _MentorProgressDialogState();
}

class _MentorProgressDialogState extends State<MentorProgressDialog> {
  String? _selectedSurah;
  final TextEditingController _startAyatController = TextEditingController(
    text: '1',
  );
  final TextEditingController _endAyatController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _tajwidController = TextEditingController(
    text: '80',
  );
  final TextEditingController _lancarController = TextEditingController(
    text: '80',
  );
  final _formKey = GlobalKey<FormState>();

  String _submissionType = 'Ziyadah'; // Ziyadah or Muroja'ah
  int _tajwidScore = 80;
  int _lancarScore = 80;

  @override
  void dispose() {
    _startAyatController.dispose();
    _endAyatController.dispose();
    _notesController.dispose();
    _tajwidController.dispose();
    _lancarController.dispose();
    super.dispose();
  }

  int get _maxAyat {
    if (_selectedSurah == null) return 0;
    final surah = QuranData.getSurahByName(_selectedSurah!);
    return surah?.numberOfAyahs ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: SolariumCard(
        padding: const EdgeInsets.all(20),
        margin: EdgeInsets.zero,
        borderRadius: 28,
        glassVariant: SolariumGlassVariant.modal,
        enableBlur: true,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(isDark, primaryColor),
                const SizedBox(height: 20),

                // 1. Jenis Setoran
                _buildSectionTitle('1. Jenis Setoran', isDark),
                const SizedBox(height: 8),
                _buildTypeSelector(primaryColor, isDark),
                const SizedBox(height: 16),

                // 2. Surah
                _buildSectionTitle('2. Pilih Surah', isDark),
                const SizedBox(height: 8),
                _buildSurahField(isDark),
                const SizedBox(height: 16),

                // 3. Rentang Ayat
                _buildSectionTitle('3. Rentang Ayat', isDark),
                const SizedBox(height: 8),
                _buildAyatRangeFields(isDark),
                const SizedBox(height: 20),

                // 4. Penilaian Terstruktur
                _buildSectionTitle('4. Penilaian Simak', isDark),
                const SizedBox(height: 12),
                _buildScoreSlider('Tajwid', _tajwidScore, _tajwidController, (
                  val,
                ) {
                  setState(() {
                    _tajwidScore = val.toInt();
                    _tajwidController.text = _tajwidScore.toString();
                  });
                }, isDark),
                _buildScoreSlider(
                  'Kelancaran',
                  _lancarScore,
                  _lancarController,
                  (val) {
                    setState(() {
                      _lancarScore = val.toInt();
                      _lancarController.text = _lancarScore.toString();
                    });
                  },
                  isDark,
                ),

                const SizedBox(height: 16),

                // 5. Catatan Mentor
                _buildSectionTitle('5. Catatan & Feedback', isDark),
                const SizedBox(height: 8),
                _buildNotesField(isDark),
                const SizedBox(height: 24),

                _buildActions(primaryColor),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark, Color primaryColor) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.stars_rounded, color: primaryColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Rubrik Penilaian Hafalan',
                style: AppTypography.titleMedium(isDark: isDark),
              ),
              Text(
                widget.santri.name,
                style: AppTypography.bodySmall(isDark: isDark),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Text(title, style: AppTypography.bodyBold(isDark: isDark));
  }

  Widget _buildTypeSelector(Color primaryColor, bool isDark) {
    return Row(
      children:
          ['Ziyadah', 'Muroja\'ah'].map((type) {
            final isSelected = _submissionType == type;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: InkWell(
                  onTap: () => setState(() => _submissionType = type),
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color:
                          isSelected
                              ? primaryColor
                              : AppColors.surfaceControl(isDark),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            isSelected
                                ? primaryColor.withValues(alpha: 0.5)
                                : AppColors.borderSubtle(isDark),
                      ),
                      boxShadow:
                          isSelected
                              ? [
                                BoxShadow(
                                  color: primaryColor.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                              : [],
                    ),
                    child: Center(
                      child: Text(
                        type,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w600,
                          color:
                              isSelected
                                  ? AppColors.onAccent(primaryColor)
                                  : AppColors.textPrimary(isDark),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildSurahField(bool isDark) {
    return Autocomplete<Surah>(
      displayStringForOption: (Surah option) => option.name,
      optionsBuilder: (TextEditingValue textEditingValue) {
        final query = textEditingValue.text.trim().toLowerCase();
        if (query.isEmpty) return const Iterable<Surah>.empty();

        // 1. Check if query is numeric (Search by Number)
        final queryNumber = int.tryParse(query);
        if (queryNumber != null && queryNumber > 0 && queryNumber <= 114) {
          final surah = QuranData.surahs.firstWhere(
            (s) => s.number == queryNumber,
          );
          return [surah];
        }

        // 2. String based matching
        final results =
            QuranData.surahs.where((Surah option) {
              final cleanName = option.name.toLowerCase().replaceAll(
                RegExp(r'[^a-z]'),
                '',
              );
              final cleanQuery = query.replaceAll(RegExp(r'[^a-z]'), '');

              return option.name.toLowerCase().contains(query) ||
                  cleanName.contains(cleanQuery);
            }).toList();

        // 3. Smart Sorting: exact match > starts with > contains
        results.sort((a, b) {
          final aLower = a.name.toLowerCase();
          final bLower = b.name.toLowerCase();

          if (aLower == query) return -1;
          if (bLower == query) return 1;

          final aStarts = aLower.startsWith(query);
          final bStarts = bLower.startsWith(query);
          if (aStarts && !bStarts) return -1;
          if (!aStarts && bStarts) return 1;

          return 0;
        });

        return results.take(8); // limit to 8 for efficiency
      },
      onSelected: (Surah selection) {
        setState(() {
          _selectedSurah = selection.name;
          _endAyatController.text = selection.numberOfAyahs.toString();
        });
      },
      // Premium Custom List UI
      optionsViewBuilder: (context, onSelected, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(16),
            color: Colors.transparent,
            child: Container(
              width:
                  MediaQuery.of(context).size.width - 72, // match field width
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: AppColors.glassModal(isDark),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.glassBorder(isDark)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: ListView.separated(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  itemCount: options.length,
                  separatorBuilder:
                      (_, __) =>
                          Divider(height: 1, color: AppColors.divider(isDark)),
                  itemBuilder: (context, index) {
                    final surah = options.elementAt(index);
                    return InkWell(
                      onTap: () => onSelected(surah),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary
                                    .withValues(alpha: isDark ? 0.18 : 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  surah.number.toString(),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    surah.name,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary(isDark),
                                    ),
                                  ),
                                  Text(
                                    'Juz ${surah.juz} - ${surah.numberOfAyahs} Ayat',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      color: AppColors.textTertiary(isDark),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 12,
                              color: AppColors.borderSubtle(isDark),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          style: AppTypography.bodyMedium(isDark: isDark),
          decoration: _buildInputDecoration(
            isDark,
            'Cari nama atau nomor surah (1-114)...',
            Icons.search,
          ),
          validator: (val) => _selectedSurah == null ? 'Pilih surah' : null,
        );
      },
    );
  }

  Widget _buildAyatRangeFields(bool isDark) {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _startAyatController,
            keyboardType: TextInputType.number,
            style: AppTypography.bodyMedium(isDark: isDark),
            decoration: _buildInputDecoration(isDark, 'Mulai', null),
            validator: (val) => (val == null || val.isEmpty) ? 'Mulai' : null,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('s/d', style: AppTypography.labelMedium(isDark: isDark)),
        ),
        Expanded(
          child: TextFormField(
            controller: _endAyatController,
            keyboardType: TextInputType.number,
            style: AppTypography.bodyMedium(isDark: isDark),
            decoration: _buildInputDecoration(isDark, 'Akhir', null).copyWith(
              suffixText: _selectedSurah != null ? '/$_maxAyat' : null,
            ),
            validator: (val) {
              if (val == null || val.isEmpty) return 'Akhir';
              final start = int.tryParse(_startAyatController.text) ?? 0;
              final end = int.tryParse(val) ?? 0;
              if (end < start) return 'Invalid';
              if (end > _maxAyat) return 'Max $_maxAyat';
              return null;
            },
          ),
        ),
      ],
    );
  }

  Widget _buildScoreSlider(
    String label,
    int value,
    TextEditingController controller,
    ValueChanged<double> onChanged,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTypography.labelMedium(isDark: isDark)),
            Row(
              children: [
                Container(
                  width: 50,
                  height: 32,
                  margin: const EdgeInsets.only(right: 8),
                  child: TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _getScoreColor(value),
                    ),
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.zero,
                      filled: true,
                      fillColor: AppColors.surfaceControl(isDark),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: AppColors.borderSubtle(isDark),
                        ),
                      ),
                    ),
                    onChanged: (text) {
                      final newVal = int.tryParse(text);
                      if (newVal != null && newVal >= 0 && newVal <= 100) {
                        setState(() {
                          if (label == 'Tajwid') {
                            _tajwidScore = newVal;
                          } else {
                            _lancarScore = newVal;
                          }
                        });
                      }
                    },
                  ),
                ),
                Text(
                  '/ 100',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppColors.textTertiary(isDark),
                  ),
                ),
              ],
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 6,
            activeTrackColor: _getScoreColor(value),
            inactiveTrackColor: AppColors.surfaceControl(isDark),
            thumbColor: Colors.white,
            thumbShape: const RoundSliderThumbShape(
              enabledThumbRadius: 8,
              elevation: 4,
            ),
            overlayColor: _getScoreColor(value).withValues(alpha: 0.12),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            valueIndicatorShape: const PaddleSliderValueIndicatorShape(),
            valueIndicatorColor: _getScoreColor(value),
            valueIndicatorTextStyle: const TextStyle(color: Colors.white),
          ),
          child: Slider(
            value: value.toDouble(),
            min: 0,
            max: 100,
            divisions: 100,
            label: value.toString(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildNotesField(bool isDark) {
    return TextFormField(
      controller: _notesController,
      maxLines: 2,
      style: AppTypography.bodyMedium(isDark: isDark),
      decoration: _buildInputDecoration(
        isDark,
        'Tambahkan catatan khusus...',
        null,
      ),
    );
  }

  Widget _buildActions(Color primaryColor) {
    return Row(
      children: [
        Expanded(
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Batal',
              style: AppTypography.bodyBold(
                color: AppColors.textSecondary(
                  Theme.of(context).brightness == Brightness.dark,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: _handleSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text(
              'Simpan Nilai',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                color: AppColors.onAccent(primaryColor),
              ),
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _buildInputDecoration(
    bool isDark,
    String hint,
    IconData? icon,
  ) {
    final theme = Theme.of(context);
    return solariumInputDecoration(
      context,
      hintText: hint,
      prefixIcon: icon,
      accentColor: theme.colorScheme.primary,
      fillColor: AppColors.surfaceControl(isDark),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: GoogleFonts.plusJakartaSans(
        color: AppColors.textTertiary(isDark),
        fontSize: 14,
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 85) return Colors.green;
    if (score >= 70) return Colors.orange;
    return Colors.red;
  }

  void _handleSave() {
    if (_formKey.currentState!.validate()) {
      final start = int.parse(_startAyatController.text);
      final end = int.parse(_endAyatController.text);

      final result = {
        'surahName': _selectedSurah,
        'startAyat': start,
        'endAyat': end,
        'type': _submissionType,
        'assessment': {'tajwid': _tajwidScore, 'lancar': _lancarScore},
        'notes': _notesController.text,
        'date': DateTime.now(),
      };

      Navigator.pop(context, result);
    }
  }
}
