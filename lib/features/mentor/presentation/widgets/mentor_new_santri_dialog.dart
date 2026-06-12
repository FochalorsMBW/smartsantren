import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/solarium_card.dart';
import '../../../../core/widgets/solarium_date_picker.dart';
import '../../../../core/widgets/solarium_input.dart';
import '../../../../core/widgets/solarium_toast.dart';
import '../../../admin/presentation/widgets/surah_picker_sheet.dart';
import '../../../admin/presentation/widgets/west_sumatra_regions.dart';
import '../../../notifications/presentation/cubit/notification_cubit.dart';
import '../../domain/entities/santri_personalia_form_data.dart';
import '../cubit/mentor_cubit.dart';

class MentorNewSantriDialog extends StatefulWidget {
  const MentorNewSantriDialog({super.key});

  @override
  State<MentorNewSantriDialog> createState() => _MentorNewSantriDialogState();
}

class _MentorNewSantriDialogState extends State<MentorNewSantriDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _targetController = TextEditingController();
  final _pobController = TextEditingController();
  final _dobController = TextEditingController();
  final _hpController = TextEditingController();
  final _addressDetailController = TextEditingController();
  final _waliController = TextEditingController();
  final _tahunMasukController = TextEditingController(
    text: DateTime.now().year.toString(),
  );

  String _gender = 'Laki-laki';
  String? _selectedRegency;
  String? _selectedDistrict;

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _pobController.dispose();
    _dobController.dispose();
    _hpController.dispose();
    _addressDetailController.dispose();
    _waliController.dispose();
    _tahunMasukController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mediaQuery = MediaQuery.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = theme.colorScheme.primary;
    final isCompact = mediaQuery.size.width < 600;
    final districtOptions = westSumatraDistrictsFor(_selectedRegency);
    final availableHeight =
        mediaQuery.size.height -
        mediaQuery.padding.top -
        mediaQuery.padding.bottom -
        mediaQuery.viewInsets.bottom;
    final maxDialogHeight =
        isCompact
            ? (availableHeight - 24).clamp(420.0, mediaQuery.size.height * 0.92)
            : mediaQuery.size.height * 0.86;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isCompact ? 14 : 40,
        vertical: isCompact ? 12 : 40,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 560, maxHeight: maxDialogHeight),
        child: SolariumCard(
          padding: EdgeInsets.zero,
          borderRadius: 24,
          glassVariant: SolariumGlassVariant.modal,
          enableBlur: true,
          blurSigma: 18,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(isDark, accentColor),
              Flexible(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: _nameController,
                          style: _fieldTextStyle(isDark),
                          decoration: _inputDecoration(
                            labelText: 'Nama Lengkap Santri',
                            hintText: 'Nama lengkap santri',
                            prefixIcon: Icons.person_outline,
                            isDark: isDark,
                            accentColor: accentColor,
                          ),
                          validator: (value) {
                            final name = value?.trim() ?? '';
                            if (name.isEmpty) return 'Nama wajib diisi';
                            if (name.length < 3) {
                              return 'Nama minimal 3 karakter';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildGenderControl(isDark, accentColor),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _targetController,
                          readOnly: true,
                          style: _fieldTextStyle(isDark),
                          onTap: () => _showSurahPicker(isDark, accentColor),
                          decoration: _inputDecoration(
                            labelText: 'Target Hafalan Awal',
                            hintText: 'Pilih Surah',
                            prefixIcon: Icons.flag_outlined,
                            suffixIcon: Icon(
                              Icons.arrow_drop_down_circle_outlined,
                              color: accentColor.withValues(alpha: 0.58),
                              size: 20,
                            ),
                            isDark: isDark,
                            accentColor: accentColor,
                          ),
                          validator:
                              (value) =>
                                  value == null || value.trim().isEmpty
                                      ? 'Target hafalan wajib dipilih'
                                      : null,
                        ),
                        _buildSectionHeader('1. Data Pribadi', accentColor),
                        TextFormField(
                          controller: _pobController,
                          style: _fieldTextStyle(isDark),
                          decoration: _inputDecoration(
                            labelText: 'Tempat Lahir',
                            prefixIcon: Icons.location_on_outlined,
                            isDark: isDark,
                            accentColor: accentColor,
                          ),
                          validator:
                              (value) =>
                                  value == null || value.trim().isEmpty
                                      ? 'Tempat lahir wajib diisi'
                                      : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _dobController,
                          readOnly: true,
                          style: _fieldTextStyle(isDark),
                          onTap: _selectBirthDate,
                          decoration: _inputDecoration(
                            labelText: 'Tanggal Lahir',
                            hintText: 'Pilih Tanggal',
                            prefixIcon: Icons.calendar_today_outlined,
                            isDark: isDark,
                            accentColor: accentColor,
                          ),
                          validator:
                              (value) =>
                                  value == null || value.trim().isEmpty
                                      ? 'Tanggal lahir wajib dipilih'
                                      : null,
                        ),
                        _buildSectionHeader(
                          '2. Kontak & Keluarga',
                          accentColor,
                        ),
                        TextFormField(
                          controller: _hpController,
                          keyboardType: TextInputType.phone,
                          inputFormatters: const [_PhoneAutoFormatter()],
                          style: _fieldTextStyle(isDark),
                          decoration: _inputDecoration(
                            labelText: 'Nomor HP Aktif',
                            hintText: 'Contoh: +62 812xxxx',
                            prefixIcon: Icons.phone_android_outlined,
                            isDark: isDark,
                            accentColor: accentColor,
                          ),
                          validator: _validateOptionalPhone,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedRegency,
                          isExpanded: true,
                          style: _fieldTextStyle(isDark),
                          dropdownColor:
                              isDark ? const Color(0xFF1E1E1E) : Colors.white,
                          decoration: _inputDecoration(
                            labelText: 'Kabupaten/Kota',
                            prefixIcon: Icons.location_city_outlined,
                            isDark: isDark,
                            accentColor: accentColor,
                          ),
                          items:
                              westSumatraRegions
                                  .map(
                                    (region) => DropdownMenuItem(
                                      value: region.name,
                                      child: Text(
                                        region.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedRegency = value;
                              _selectedDistrict = null;
                            });
                          },
                          validator:
                              (value) =>
                                  value == null || value.isEmpty
                                      ? 'Kabupaten/kota wajib dipilih'
                                      : null,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue:
                              districtOptions.contains(_selectedDistrict)
                                  ? _selectedDistrict
                                  : null,
                          isExpanded: true,
                          style: _fieldTextStyle(isDark),
                          dropdownColor:
                              isDark ? const Color(0xFF1E1E1E) : Colors.white,
                          decoration: _inputDecoration(
                            labelText: 'Kecamatan',
                            hintText:
                                _selectedRegency == null
                                    ? 'Pilih kabupaten/kota dulu'
                                    : 'Pilih kecamatan',
                            prefixIcon: Icons.map_outlined,
                            isDark: isDark,
                            accentColor: accentColor,
                          ),
                          items:
                              districtOptions
                                  .map(
                                    (district) => DropdownMenuItem(
                                      value: district,
                                      child: Text(
                                        district,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                          onChanged:
                              districtOptions.isEmpty
                                  ? null
                                  : (value) {
                                    setState(() => _selectedDistrict = value);
                                  },
                          validator:
                              (value) =>
                                  value == null || value.isEmpty
                                      ? 'Kecamatan wajib dipilih'
                                      : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _addressDetailController,
                          maxLines: 2,
                          style: _fieldTextStyle(isDark),
                          decoration: _inputDecoration(
                            labelText: 'Nagari/Kelurahan & Detail Alamat',
                            hintText: 'Nagari, jorong, atau nama jalan',
                            prefixIcon: Icons.home_outlined,
                            isDark: isDark,
                            accentColor: accentColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _waliController,
                          style: _fieldTextStyle(isDark),
                          decoration: _inputDecoration(
                            labelText: 'Nama Wali Santri',
                            prefixIcon: Icons.family_restroom_outlined,
                            isDark: isDark,
                            accentColor: accentColor,
                          ),
                        ),
                        _buildSectionHeader('3. Status Akademik', accentColor),
                        TextFormField(
                          controller: _tahunMasukController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(4),
                          ],
                          style: _fieldTextStyle(isDark),
                          validator: _validateEntryYear,
                          decoration: _inputDecoration(
                            labelText: 'Tahun Masuk',
                            prefixIcon: Icons.school_outlined,
                            suffixIcon: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                InkWell(
                                  onTap: () => _adjustEntryYear(1),
                                  child: Icon(
                                    Icons.keyboard_arrow_up,
                                    size: 18,
                                    color: accentColor,
                                  ),
                                ),
                                InkWell(
                                  onTap: () => _adjustEntryYear(-1),
                                  child: Icon(
                                    Icons.keyboard_arrow_down,
                                    size: 18,
                                    color: accentColor,
                                  ),
                                ),
                              ],
                            ),
                            isDark: isDark,
                            accentColor: accentColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildApprovalNotice(isDark, accentColor),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accentColor,
                              foregroundColor: AppColors.onAccent(accentColor),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: _submit,
                            icon: const Icon(Icons.how_to_reg_rounded),
                            label: Text(
                              'Ajukan Pendaftaran',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark, Color accentColor) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 16, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accentColor,
            accentColor.withValues(alpha: isDark ? 0.74 : 0.82),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ajukan Santri Baru',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Lengkapi data inti. Admin akan meninjau sebelum aktif.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded, color: Colors.white),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenderControl(bool isDark, Color accentColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Jenis Kelamin',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary(isDark),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Laki-laki', label: Text('Laki-laki')),
              ButtonSegment(value: 'Perempuan', label: Text('Perempuan')),
            ],
            selected: {_gender},
            onSelectionChanged: (value) {
              setState(() => _gender = value.first);
            },
            style: SegmentedButton.styleFrom(
              selectedBackgroundColor: accentColor.withValues(alpha: 0.1),
              selectedForegroundColor: accentColor,
              foregroundColor: AppColors.textSecondary(isDark),
              side: BorderSide(color: AppColors.border(isDark)),
              textStyle: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, Color accentColor) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 14),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title.toUpperCase(),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApprovalNotice(bool isDark, Color accentColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.accentSurface(accentColor, isDark),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withValues(alpha: 0.16)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: accentColor, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Santri baru masuk antrean Admin. Data muncul di direktori dan bimbingan setelah disetujui.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                height: 1.35,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary(isDark),
              ),
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _fieldTextStyle(bool isDark) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary(isDark),
    );
  }

  InputDecoration _inputDecoration({
    required String labelText,
    required bool isDark,
    required Color accentColor,
    String? hintText,
    IconData? prefixIcon,
    Widget? suffixIcon,
  }) {
    return solariumInputDecoration(
      context,
      labelText: labelText,
      hintText: hintText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      accentColor: accentColor,
      fillColor: AppColors.surfaceControl(isDark),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  void _showSurahPicker(bool isDark, Color accentColor) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => SurahPickerSheet(
            initialValue: _targetController.text,
            onSelected:
                (value) => setState(() => _targetController.text = value),
            accentColor: accentColor,
            isDark: isDark,
          ),
    );
  }

  Future<void> _selectBirthDate() async {
    final selected = await SolariumDatePicker.show(
      context,
      initialDate: DateTime(DateTime.now().year - 12),
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
      initialText: _dobController.text,
    );
    if (selected == null || !mounted) return;
    setState(() => _dobController.text = SolariumDatePicker.format(selected));
  }

  String? _validateOptionalPhone(String? value) {
    final phone = SantriPersonaliaFormData.normalizePhone(value ?? '');
    if (phone.isEmpty) return null;
    if (phone.length < 10 || phone.length > 15) {
      return 'Nomor HP tidak valid';
    }
    return null;
  }

  String? _validateEntryYear(String? value) {
    final currentYear = DateTime.now().year;
    final year = int.tryParse((value ?? '').trim());
    if (year == null) return 'Tahun wajib diisi';
    if (year < 1900) return 'Tahun tidak valid';
    if (year > currentYear) return 'Tahun masuk maksimal $currentYear';
    return null;
  }

  void _adjustEntryYear(int delta) {
    final currentYear = DateTime.now().year;
    final current =
        int.tryParse(_tahunMasukController.text.trim()) ?? currentYear;
    final next = (current + delta).clamp(1900, currentYear);
    setState(() => _tahunMasukController.text = next.toString());
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final mentorCubit = context.read<MentorCubit>();
    final notificationCubit = context.read<NotificationCubit>();
    final navigator = Navigator.of(context);
    final name = _nameController.text.trim();
    final formData = SantriPersonaliaFormData(
      gender: _gender,
      target: _targetController.text,
      placeOfBirth: _pobController.text,
      dateOfBirth: _dobController.text,
      phone: _hpController.text,
      regency: _selectedRegency,
      district: _selectedDistrict,
      addressDetail: _addressDetailController.text,
      guardianName: _waliController.text,
      entryYear: _tahunMasukController.text,
    );

    final success = await mentorCubit.submitRegistrationRequest(
      name,
      target: _targetController.text,
      personalia: formData.toPersonalia(),
    );
    if (!mounted) return;
    if (!success) {
      SolariumToast.showError(
        context,
        'Izin tambah santri mentor sedang dinonaktifkan.',
      );
      return;
    }
    notificationCubit.addNotification(
      type: 'registration',
      title: 'Pengajuan Santri Baru',
      body: '$name diajukan oleh mentor.',
    );

    HapticFeedback.heavyImpact();
    SolariumToast.showSuccess(
      context,
      'Pengajuan pendaftaran $name berhasil dikirim ke Admin',
      fromTop: true,
    );
    navigator.pop();
  }
}

class _PhoneAutoFormatter extends TextInputFormatter {
  const _PhoneAutoFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var raw = newValue.text.replaceAll(RegExp(r'[^0-9+]'), '');
    if (raw.startsWith('+')) raw = raw.substring(1);
    if (raw.startsWith('0')) {
      raw = '62${raw.substring(1)}';
    } else if (raw.startsWith('8')) {
      raw = '62$raw';
    }

    final formatted = raw.isEmpty ? '' : '+$raw';
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
