import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/utils/quran_data.dart';
import '../../../../core/widgets/solarium_card.dart';
import '../../../mentor/data/models/santri_model.dart';

class SantriTadarusDialog extends StatefulWidget {
  final SantriModel santri;

  const SantriTadarusDialog({Key? key, required this.santri}) : super(key: key);

  @override
  State<SantriTadarusDialog> createState() => _SantriTadarusDialogState();
}

class _SantriTadarusDialogState extends State<SantriTadarusDialog> {
  String? _selectedSurah;
  final TextEditingController _ayatController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _ayatController.dispose();
    super.dispose();
  }

  int get _maxAyat {
    if (_selectedSurah == null) return 0;
    final surah = QuranData.getSurahByName(_selectedSurah!);
    return surah?.numberOfAyahs ?? 0;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSurah == null) return;

    final ayat = int.tryParse(_ayatController.text);
    if (ayat == null || ayat < 1 || ayat > _maxAyat) return;

    // Return the new TadarusLog back to the caller
    final newLog = TadarusLog(
      surahName: _selectedSurah!,
      ayat: ayat,
      date: DateTime.now(),
    );

    Navigator.of(context).pop(newLog);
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
          child: Form(
            key: _formKey,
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
                      child: Icon(Icons.menu_book, color: accentColor),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Setor Bacaan\nTadarus Hari Ini',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Surah Autocomplete
                Text(
                  '1. Surah yang Dibaca',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                ),
                const SizedBox(height: 8),
                Autocomplete<Surah>(
                  displayStringForOption: (Surah option) => option.name,
                  optionsBuilder: (TextEditingValue textEditingValue) {
                    if (textEditingValue.text == '') {
                      return const Iterable<Surah>.empty();
                    }
                    return QuranData.surahs.where((Surah option) {
                      return option.name.toLowerCase().contains(
                        textEditingValue.text.toLowerCase(),
                      );
                    });
                  },
                  onSelected: (Surah selection) {
                    setState(() {
                      _selectedSurah = selection.name;
                      _ayatController.clear();
                    });
                  },
                  fieldViewBuilder: (
                    BuildContext context,
                    TextEditingController fieldTextEditingController,
                    FocusNode fieldFocusNode,
                    VoidCallback onFieldSubmitted,
                  ) {
                    return TextFormField(
                      controller: fieldTextEditingController,
                      focusNode: fieldFocusNode,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: isDark ? Colors.white24 : Colors.black12,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: isDark ? Colors.white24 : Colors.black12,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: accentColor, width: 2),
                        ),
                        filled: true,
                        fillColor:
                            isDark
                                ? Colors.white.withOpacity(0.05)
                                : Colors.grey.shade50,
                        hintText: 'Ketik nama surah...',
                        hintStyle: GoogleFonts.plusJakartaSans(
                          color: Colors.grey,
                        ),
                        suffixIcon: const Icon(Icons.search),
                      ),
                      style: GoogleFonts.plusJakartaSans(
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Pilih surah terlebih dahulu';
                        }
                        if (_selectedSurah == null) {
                          return 'Surah harus dipilih dari daftar Dropdown';
                        }
                        return null;
                      },
                    );
                  },
                  optionsViewBuilder: (
                    BuildContext context,
                    AutocompleteOnSelected<Surah> onSelected,
                    Iterable<Surah> options,
                  ) {
                    return Align(
                      alignment: Alignment.topLeft,
                      child: Material(
                        elevation: 4.0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        clipBehavior: Clip.antiAlias,
                        color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: 200,
                            maxWidth: MediaQuery.of(context).size.width - 88,
                          ),
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: options.length,
                            itemBuilder: (BuildContext context, int index) {
                              final Surah option = options.elementAt(index);
                              return InkWell(
                                onTap: () => onSelected(option),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0,
                                    vertical: 12.0,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        option.name,
                                        style: GoogleFonts.plusJakartaSans(
                                          color:
                                              isDark
                                                  ? Colors.white
                                                  : Colors.black87,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        'Juz ${option.juz} • ${option.numberOfAyahs} Ayat',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),

                // Ayat Input
                if (_selectedSurah != null) ...[
                  Text(
                    '2. Sampai Ayat Berapa?',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _ayatController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: isDark ? Colors.white24 : Colors.black12,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: isDark ? Colors.white24 : Colors.black12,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: accentColor, width: 2),
                      ),
                      filled: true,
                      fillColor:
                          isDark
                              ? Colors.white.withOpacity(0.05)
                              : Colors.grey.shade50,
                      hintText: 'Maks. $_maxAyat ayat',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        color: Colors.grey,
                      ),
                      suffixText: '/ $_maxAyat',
                      suffixStyle: GoogleFonts.plusJakartaSans(
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: GoogleFonts.plusJakartaSans(
                      color: isDark ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Wajib diisi';
                      final num = int.tryParse(val);
                      if (num == null) return 'Format tidak valid';
                      if (num < 1) return 'Minimal ayat 1';
                      if (num > _maxAyat) {
                        return 'Maksimal ayat untuk $_selectedSurah adalah $_maxAyat';
                      }
                      return null;
                    },
                  ),
                ] else ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white10 : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark ? Colors.white12 : Colors.grey.shade300,
                      ),
                    ),
                    child: Text(
                      'Pilih Surah pada tahap 1 untuk memasukkan ayat.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.grey,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 32),

                // Submit/Cancel actions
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
                        onPressed: _selectedSurah == null ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          foregroundColor: isDark ? Colors.black : Colors.white,
                          disabledBackgroundColor:
                              isDark ? Colors.white12 : Colors.grey.shade300,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Simpan Progress',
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
      ),
    );
  }
}
