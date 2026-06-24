import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:smartsantren/core/theme/app_colors.dart';
import 'package:smartsantren/features/mentor/domain/entities/santri_personalia_form_data.dart';
import 'surah_picker_sheet.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../notifications/presentation/cubit/notification_cubit.dart';
import '../cubit/admin_cubit.dart';
import '../../../../core/widgets/solarium_card.dart';
import '../../../../core/widgets/solarium_date_picker.dart';
import '../../../../core/widgets/solarium_toast.dart';
import '../../../../core/widgets/temporary_password_dialog.dart';
import 'west_sumatra_regions.dart';

class AddUserFormDialog extends StatefulWidget {
  final UserRole initialRole;
  const AddUserFormDialog({super.key, this.initialRole = UserRole.santri});

  @override
  State<AddUserFormDialog> createState() => _AddUserFormDialogState();
}

class _AddUserFormDialogState extends State<AddUserFormDialog> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _targetController = TextEditingController(text: '');

  // Mentor Controllers
  final _whatsappController = TextEditingController();
  final _mentorAddressDetailController = TextEditingController();
  final _expertiseController = TextEditingController();

  // Santri Controllers
  final _santriPobController = TextEditingController();
  final _santriDobController = TextEditingController();
  final _santriAddressDetailController = TextEditingController();
  final _santriHpController = TextEditingController();
  final _santriWaliController = TextEditingController();
  final _santriTahunMasukController = TextEditingController(
    text: DateTime.now().year.toString(),
  );

  late final UserRole _role;
  String _selectedGender = 'Laki-laki';
  String? _selectedMentorRegency;
  String? _selectedMentorDistrict;
  String? _selectedSantriRegency;
  String? _selectedSantriDistrict;

  @override
  void initState() {
    super.initState();
    _role =
        widget.initialRole == UserRole.mentor
            ? UserRole.mentor
            : UserRole.santri;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _targetController.dispose();
    _whatsappController.dispose();
    _mentorAddressDetailController.dispose();
    _expertiseController.dispose();
    _santriPobController.dispose();
    _santriDobController.dispose();
    _santriAddressDetailController.dispose();
    _santriHpController.dispose();
    _santriWaliController.dispose();
    _santriTahunMasukController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      if (_role == UserRole.mentor) {
        await _submitMentor();
      } else {
        await _submitSantri();
      }
    }
  }

  Future<void> _submitSantri() async {
    final target = _targetController.text.trim();
    final formData = SantriPersonaliaFormData(
      gender: _selectedGender,
      target: target,
      placeOfBirth: _santriPobController.text,
      dateOfBirth: _santriDobController.text,
      phone: _santriHpController.text,
      regency: _selectedSantriRegency,
      district: _selectedSantriDistrict,
      addressDetail: _santriAddressDetailController.text,
      guardianName: _santriWaliController.text,
      entryYear: _normalizedEntryYear(),
    );

    final newUser = UserModel(
      id: context.read<AdminCubit>().repository.generateNextId(UserRole.santri),
      name: _nameController.text.trim(),
      email: null,
      role: UserRole.santri,
      personalia: formData.toPersonalia(),
    );

    await _finishSubmit(newUser, initialTarget: target);
  }

  Future<void> _submitMentor() async {
    final addressDetail = _mentorAddressDetailController.text.trim();
    final addressParts = [
      addressDetail,
      _selectedMentorDistrict,
      _selectedMentorRegency,
      westSumatraProvinceName,
    ].whereType<String>().where((part) => part.trim().isNotEmpty);

    final newUser = UserModel(
      id: context.read<AdminCubit>().repository.generateNextId(UserRole.mentor),
      name: _nameController.text.trim(),
      email: _emailController.text.trim().toLowerCase(),
      role: UserRole.mentor,
      personalia: {
        'gender': _selectedGender == 'Laki-laki' ? 'L' : 'P',
        'whatsapp': _normalizedPhone(_whatsappController.text),
        'phone': _normalizedPhone(_whatsappController.text),
        'province': westSumatraProvinceName,
        'regency': _selectedMentorRegency ?? '',
        'district': _selectedMentorDistrict ?? '',
        'address_detail': addressDetail,
        'address': addressParts.join(', '),
        'expertise': _expertiseController.text.trim(),
      },
    );

    await _finishSubmit(newUser);
  }

  String _normalizedEntryYear() {
    final currentYear = DateTime.now().year;
    final parsed = int.tryParse(_santriTahunMasukController.text.trim());
    final normalized = (parsed ?? currentYear).clamp(1900, currentYear);
    _santriTahunMasukController.text = normalized.toString();
    return normalized.toString();
  }

  void _adjustEntryYear(int delta) {
    final currentYear = DateTime.now().year;
    final current =
        int.tryParse(_santriTahunMasukController.text.trim()) ?? currentYear;
    final next = (current + delta).clamp(1900, currentYear);
    setState(() => _santriTahunMasukController.text = next.toString());
  }

  Future<void> _finishSubmit(UserModel newUser, {String? initialTarget}) async {
    final success = await context.read<AdminCubit>().addUser(
      newUser,
      initialTarget: initialTarget,
    );
    if (!mounted) return;

    if (!success) {
      SolariumToast.showError(
        context,
        'Data belum bisa disimpan. Periksa isian yang duplikat atau tidak valid.',
      );
      return;
    }

    context.read<NotificationCubit>().addNotification(
      type: 'registration',
      title:
          newUser.role == UserRole.mentor
              ? 'Mentor Baru Terdaftar'
              : 'Santri Baru Terdaftar',
      body:
          newUser.role == UserRole.mentor
              ? '${newUser.name} telah berhasil terdaftar sebagai mentor.'
              : '${newUser.name} telah berhasil ditambahkan sebagai data santri.',
    );
    HapticFeedback.mediumImpact();
    final temporaryPassword = context.read<AdminCubit>().lastTemporaryPassword;
    if (newUser.role == UserRole.mentor &&
        temporaryPassword != null &&
        temporaryPassword.isNotEmpty) {
      await showTemporaryPasswordDialog(
        context,
        accountName: newUser.name,
        password: temporaryPassword,
      );
      if (!mounted) return;
    } else {
      SolariumToast.showSuccess(
        context,
        '${newUser.name} berhasil didaftarkan',
      );
    }
    Navigator.of(context).pop();
  }

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Nama wajib diisi';
    if (name.length < 3) return 'Nama minimal 3 karakter';

    final normalized = name.toLowerCase();
    final repository = context.read<AdminCubit>().repository;
    final duplicate =
        _role == UserRole.santri
            ? repository.santris.any(
              (santri) => santri.name.trim().toLowerCase() == normalized,
            )
            : repository.users.any(
              (user) =>
                  user.role == UserRole.mentor &&
                  user.name.trim().toLowerCase() == normalized,
            );
    if (duplicate) {
      return _role == UserRole.santri
          ? 'Nama santri sudah terdaftar'
          : 'Nama mentor sudah terdaftar';
    }
    return null;
  }

  String? _validateMentorEmail(String? value) {
    final email = value?.trim().toLowerCase() ?? '';
    if (email.isEmpty) return 'Email wajib diisi';
    final valid = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
      caseSensitive: false,
    ).hasMatch(email);
    if (!valid) return 'Format email salah';

    final duplicate = context.read<AdminCubit>().repository.users.any(
      (user) => user.email?.trim().toLowerCase() == email,
    );
    if (duplicate) return 'Email sudah digunakan';
    return null;
  }

  String? _validatePhone(
    String? value, {
    required bool required,
    required String label,
  }) {
    final normalized = _normalizedPhone(value ?? '');
    if (normalized.isEmpty) return required ? '$label wajib diisi' : null;
    if (normalized.length < 10 || normalized.length > 15) {
      return '$label tidak valid';
    }
    if (_phoneExists(normalized)) return '$label sudah digunakan';
    return null;
  }

  bool _phoneExists(String normalizedPhone) {
    final repository = context.read<AdminCubit>().repository;
    bool matches(String? value) =>
        _normalizedPhone(value ?? '') == normalizedPhone;

    for (final user in repository.users) {
      if (matches(user.personalia['phone']) ||
          matches(user.personalia['hp']) ||
          matches(user.personalia['whatsapp'])) {
        return true;
      }
    }
    for (final santri in repository.santris) {
      if (matches(santri.personalia['phone']) ||
          matches(santri.personalia['hp']) ||
          matches(santri.personalia['whatsapp'])) {
        return true;
      }
    }
    return false;
  }

  String _normalizedPhone(String value) {
    var raw = value.replaceAll(RegExp(r'[^0-9+]'), '');
    if (raw.startsWith('+')) raw = raw.substring(1);
    if (raw.startsWith('0')) {
      raw = '62${raw.substring(1)}';
    } else if (raw.startsWith('8')) {
      raw = '62$raw';
    }
    return raw.isEmpty ? '' : '+$raw';
  }

  Future<void> _selectDate(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final DateTime? picked = await SolariumDatePicker.show(
      context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 10)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      initialText: controller.text,
    );
    if (picked != null) {
      setState(() {
        controller.text = SolariumDatePicker.format(picked);
      });
    }
  }

  InputDecoration _buildInputDecoration({
    required String labelText,
    required IconData prefixIcon,
    required bool isDark,
    required Color accentColor,
    String? hintText,
    String? prefixText,
  }) {
    final labelColor =
        isDark
            ? Colors.white.withValues(alpha: 0.76)
            : Colors.black.withValues(alpha: 0.62);
    final hintColor =
        isDark
            ? Colors.white.withValues(alpha: 0.42)
            : Colors.black.withValues(alpha: 0.36);
    final fieldFillColor = AppColors.surfaceControl(isDark);
    final fieldBorderColor = AppColors.border(isDark);

    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      prefixText: prefixText,
      prefixStyle: GoogleFonts.plusJakartaSans(
        color: accentColor,
        fontWeight: FontWeight.w700,
        fontSize: 14,
      ),
      hintStyle: GoogleFonts.plusJakartaSans(
        color: hintColor,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      prefixIcon: Icon(
        prefixIcon,
        color:
            isDark
                ? accentColor.withValues(alpha: 0.92)
                : accentColor.withValues(alpha: 0.88),
        size: 20,
      ),
      labelStyle: GoogleFonts.plusJakartaSans(
        color: labelColor,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      floatingLabelStyle: GoogleFonts.plusJakartaSans(
        color: labelColor,
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
      filled: true,
      fillColor: fieldFillColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: fieldBorderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: fieldBorderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: accentColor, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      floatingLabelBehavior: FloatingLabelBehavior.always,
    );
  }

  Widget _buildSectionHeader(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 16),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title.toUpperCase(),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: color.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBirthFields({
    required TextEditingController placeController,
    required TextEditingController dateController,
    required bool isDark,
    required Color accentColor,
    required bool isCompact,
  }) {
    final fieldTextStyle = GoogleFonts.plusJakartaSans(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color:
          isDark
              ? Colors.white.withValues(alpha: 0.86)
              : Colors.black.withValues(alpha: 0.78),
    );
    final placeField = TextFormField(
      controller: placeController,
      style: fieldTextStyle,
      decoration: _buildInputDecoration(
        labelText: 'Tempat Lahir',
        prefixIcon: Icons.location_on_outlined,
        isDark: isDark,
        accentColor: accentColor,
      ),
      validator:
          (val) =>
              val == null || val.trim().isEmpty
                  ? 'Tempat lahir wajib diisi'
                  : null,
    );

    final dateField = TextFormField(
      controller: dateController,
      readOnly: true,
      onTap: () => _selectDate(context, dateController),
      style: fieldTextStyle,
      decoration: _buildInputDecoration(
        labelText: isCompact ? 'Tanggal Lahir' : 'Tgl Lahir',
        prefixIcon: Icons.calendar_today_outlined,
        isDark: isDark,
        accentColor: accentColor,
        hintText: 'Pilih Tanggal',
      ),
      validator:
          (val) =>
              val == null || val.trim().isEmpty
                  ? 'Tanggal lahir wajib dipilih'
                  : null,
    );

    if (isCompact) {
      return Column(
        children: [placeField, const SizedBox(height: 16), dateField],
      );
    }

    return Row(
      children: [
        Expanded(flex: 3, child: placeField),
        const SizedBox(width: 12),
        Expanded(flex: 2, child: dateField),
      ],
    );
  }

  Widget _buildSubmitButton({
    required Color accentColor,
    required bool isCompact,
  }) {
    final onAccentColor =
        ThemeData.estimateBrightnessForColor(accentColor) == Brightness.dark
            ? Colors.white
            : Colors.black;

    return SizedBox(
      width: double.infinity,
      height: isCompact ? 52 : 56,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: accentColor,
          foregroundColor: onAccentColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(isCompact ? 18 : 20),
          ),
          elevation: 8,
          shadowColor: accentColor.withValues(alpha: 0.3),
        ),
        onPressed: () => _submit(),
        icon: const Icon(Icons.how_to_reg_rounded, size: 22),
        label: Text(
          'Konfirmasi & Daftarkan',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            fontSize: isCompact ? 14 : 16,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mediaQuery = MediaQuery.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isCompact = mediaQuery.size.width < 600;
    final accentColor = theme.colorScheme.primary;
    final secondaryTextColor =
        isDark
            ? Colors.white.withValues(alpha: 0.64)
            : Colors.black.withValues(alpha: 0.56);
    final formLabelTextColor =
        isDark
            ? Colors.white.withValues(alpha: 0.76)
            : Colors.black.withValues(alpha: 0.62);
    final controlBorderColor =
        isDark
            ? Colors.white.withValues(alpha: 0.13)
            : Colors.black.withValues(alpha: 0.08);
    final fieldTextStyle = GoogleFonts.plusJakartaSans(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color:
          isDark
              ? Colors.white.withValues(alpha: 0.86)
              : Colors.black.withValues(alpha: 0.78),
    );
    final mentorDistrictOptions = westSumatraDistrictsFor(
      _selectedMentorRegency,
    );
    final santriDistrictOptions = westSumatraDistrictsFor(
      _selectedSantriRegency,
    );
    final availableHeight =
        mediaQuery.size.height -
        mediaQuery.padding.top -
        mediaQuery.padding.bottom -
        mediaQuery.viewInsets.bottom;
    final maxDialogHeight =
        isCompact
            ? (availableHeight - 24).clamp(360.0, mediaQuery.size.height * 0.92)
            : mediaQuery.size.height * 0.85;
    final dialogPadding =
        isCompact
            ? const EdgeInsets.fromLTRB(20, 22, 20, 18)
            : const EdgeInsets.all(32);

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isCompact ? 16 : 40,
        vertical: isCompact ? 12 : 40,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 600,
          maxHeight: maxDialogHeight.toDouble(),
        ),
        child: SolariumCard(
          padding: dialogPadding,
          enableBlur: true,
          blurSigma: 18,
          glassVariant: SolariumGlassVariant.modal,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _role == UserRole.mentor
                              ? 'Pendaftaran Mentor Baru'
                              : 'Pendaftaran Santri Baru',
                          style: GoogleFonts.plusJakartaSans(
                            color: accentColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          _role == UserRole.mentor
                              ? 'Lengkapi data inti mentor berikut.'
                              : 'Lengkapi data inti santri berikut.',
                          style: GoogleFonts.plusJakartaSans(
                            color: secondaryTextColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close,
                      size: 20,
                      color:
                          isDark
                              ? Colors.white.withValues(alpha: 0.72)
                              : Colors.black.withValues(alpha: 0.58),
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              SizedBox(height: isCompact ? 18 : 24),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.only(bottom: isCompact ? 18 : 12),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: _nameController,
                          style: fieldTextStyle,
                          decoration: _buildInputDecoration(
                            labelText:
                                _role == UserRole.mentor
                                    ? 'Nama Lengkap Mentor'
                                    : 'Nama Lengkap Santri',
                            hintText:
                                _role == UserRole.mentor
                                    ? 'Nama lengkap mentor'
                                    : 'Nama lengkap santri',
                            prefixIcon: Icons.person_outline,
                            isDark: isDark,
                            accentColor: accentColor,
                          ),
                          validator: _validateName,
                        ),
                        const SizedBox(height: 16),

                        // -- Common Gender Selection --
                        Text(
                          'Jenis Kelamin',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: formLabelTextColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<String>(
                            segments: const [
                              ButtonSegment(
                                value: 'Laki-laki',
                                label: Text(
                                  'Laki-laki',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              ButtonSegment(
                                value: 'Perempuan',
                                label: Text(
                                  'Perempuan',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                            selected: {_selectedGender},
                            onSelectionChanged:
                                (val) =>
                                    setState(() => _selectedGender = val.first),
                            style: SegmentedButton.styleFrom(
                              selectedBackgroundColor: accentColor.withValues(
                                alpha: 0.1,
                              ),
                              selectedForegroundColor: accentColor,
                              foregroundColor: formLabelTextColor,
                              iconColor: formLabelTextColor,
                              textStyle: GoogleFonts.plusJakartaSans(
                                fontSize: isCompact ? 12 : 13,
                                fontWeight: FontWeight.w600,
                              ),
                              side: BorderSide(color: controlBorderColor),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        if (_role == UserRole.mentor) ...[
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: fieldTextStyle,
                            decoration: _buildInputDecoration(
                              labelText: 'Alamat Email',
                              prefixIcon: Icons.email_outlined,
                              isDark: isDark,
                              accentColor: accentColor,
                            ),
                            validator: _validateMentorEmail,
                          ),
                        ],

                        if (_role == UserRole.santri) ...[
                          TextFormField(
                            controller: _targetController,
                            readOnly: true,
                            onTap: () {
                              AppPopup.sheet(
                                context,
                                builder:
                                    (ctx) => SurahPickerSheet(
                                      initialValue: _targetController.text,
                                      onSelected: (val) {
                                        setState(
                                          () => _targetController.text = val,
                                        );
                                      },
                                      accentColor: accentColor,
                                      isDark: isDark,
                                    ),
                              );
                            },
                            style: fieldTextStyle,
                            decoration: _buildInputDecoration(
                              labelText: 'Target Hafalan Awal',
                              prefixIcon: Icons.flag_outlined,
                              isDark: isDark,
                              accentColor: accentColor,
                              hintText: 'Pilih Surah',
                            ).copyWith(
                              suffixIcon: Icon(
                                Icons.arrow_drop_down_circle_outlined,
                                color: accentColor.withValues(alpha: 0.5),
                                size: 20,
                              ),
                            ),
                            validator:
                                (val) =>
                                    val == null || val.trim().isEmpty
                                        ? 'Target hafalan wajib dipilih'
                                        : null,
                          ),
                          _buildSectionHeader('1. Data Pribadi', accentColor),
                          _buildBirthFields(
                            placeController: _santriPobController,
                            dateController: _santriDobController,
                            isDark: isDark,
                            accentColor: accentColor,
                            isCompact: isCompact,
                          ),
                          _buildSectionHeader(
                            '2. Kontak & Keluarga',
                            accentColor,
                          ),
                          TextFormField(
                            controller: _santriHpController,
                            keyboardType: TextInputType.phone,
                            style: fieldTextStyle,
                            decoration: _buildInputDecoration(
                              labelText: 'Nomor HP Aktif',
                              prefixIcon: Icons.phone_android_outlined,
                              isDark: isDark,
                              accentColor: accentColor,
                              hintText: 'Contoh: +62 812xxxx',
                            ),
                            inputFormatters: const [PhoneAutoFormatter()],
                            validator:
                                (val) => _validatePhone(
                                  val,
                                  required: false,
                                  label: 'Nomor HP',
                                ),
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedSantriRegency,
                            isExpanded: true,
                            style: fieldTextStyle,
                            dropdownColor:
                                isDark ? const Color(0xFF1E1E1E) : Colors.white,
                            decoration: _buildInputDecoration(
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
                            onChanged: (val) {
                              setState(() {
                                _selectedSantriRegency = val;
                                _selectedSantriDistrict = null;
                              });
                            },
                            validator:
                                (val) =>
                                    val == null || val.isEmpty
                                        ? 'Kabupaten/kota wajib dipilih'
                                        : null,
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            initialValue:
                                santriDistrictOptions.contains(
                                      _selectedSantriDistrict,
                                    )
                                    ? _selectedSantriDistrict
                                    : null,
                            isExpanded: true,
                            style: fieldTextStyle,
                            dropdownColor:
                                isDark ? const Color(0xFF1E1E1E) : Colors.white,
                            decoration: _buildInputDecoration(
                              labelText: 'Kecamatan',
                              prefixIcon: Icons.map_outlined,
                              isDark: isDark,
                              accentColor: accentColor,
                              hintText:
                                  _selectedSantriRegency == null
                                      ? 'Pilih kabupaten/kota dulu'
                                      : 'Pilih kecamatan',
                            ),
                            items:
                                santriDistrictOptions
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
                                santriDistrictOptions.isEmpty
                                    ? null
                                    : (val) {
                                      setState(() {
                                        _selectedSantriDistrict = val;
                                      });
                                    },
                            validator:
                                (val) =>
                                    val == null || val.isEmpty
                                        ? 'Kecamatan wajib dipilih'
                                        : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _santriAddressDetailController,
                            maxLines: 2,
                            style: fieldTextStyle,
                            decoration: _buildInputDecoration(
                              labelText: 'Nagari/Kelurahan & Detail Alamat',
                              prefixIcon: Icons.home_outlined,
                              isDark: isDark,
                              accentColor: accentColor,
                              hintText: 'Nagari, jorong, atau nama jalan',
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _santriWaliController,
                            style: fieldTextStyle,
                            decoration: _buildInputDecoration(
                              labelText: 'Nama Wali Santri',
                              prefixIcon: Icons.family_restroom_outlined,
                              isDark: isDark,
                              accentColor: accentColor,
                            ),
                          ),
                          _buildSectionHeader(
                            '3. Status Akademik',
                            accentColor,
                          ),
                          TextFormField(
                            controller: _santriTahunMasukController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                            ],
                            style: fieldTextStyle,
                            validator: (val) {
                              final currentYear = DateTime.now().year;
                              final year = int.tryParse((val ?? '').trim());
                              if (year == null) return 'Tahun wajib diisi';
                              if (year < 1900) return 'Tahun tidak valid';
                              if (year > currentYear) {
                                return 'Tahun masuk maksimal $currentYear';
                              }
                              return null;
                            },
                            decoration: _buildInputDecoration(
                              labelText: 'Tahun Masuk',
                              prefixIcon: Icons.school_outlined,
                              isDark: isDark,
                              accentColor: accentColor,
                            ).copyWith(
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
                            ),
                          ),
                        ],

                        // -- Mentor Specific Fields --
                        if (_role == UserRole.mentor) ...[
                          _buildSectionHeader(
                            '1. Kontak & Wilayah',
                            accentColor,
                          ),
                          TextFormField(
                            controller: _whatsappController,
                            keyboardType: TextInputType.phone,
                            style: fieldTextStyle,
                            decoration: _buildInputDecoration(
                              labelText: 'Nomor WhatsApp',
                              prefixIcon: Icons.chat_outlined,
                              isDark: isDark,
                              accentColor: accentColor,
                              hintText: 'Contoh: +62 812xxxx',
                            ),
                            inputFormatters: const [PhoneAutoFormatter()],
                            validator:
                                (val) => _validatePhone(
                                  val,
                                  required: true,
                                  label: 'WhatsApp',
                                ),
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedMentorRegency,
                            isExpanded: true,
                            style: fieldTextStyle,
                            dropdownColor:
                                isDark ? const Color(0xFF1E1E1E) : Colors.white,
                            decoration: _buildInputDecoration(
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
                            onChanged: (val) {
                              setState(() {
                                _selectedMentorRegency = val;
                                _selectedMentorDistrict = null;
                              });
                            },
                            validator:
                                (val) =>
                                    val == null || val.isEmpty
                                        ? 'Kabupaten/kota wajib dipilih'
                                        : null,
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            initialValue:
                                mentorDistrictOptions.contains(
                                      _selectedMentorDistrict,
                                    )
                                    ? _selectedMentorDistrict
                                    : null,
                            isExpanded: true,
                            style: fieldTextStyle,
                            dropdownColor:
                                isDark ? const Color(0xFF1E1E1E) : Colors.white,
                            decoration: _buildInputDecoration(
                              labelText: 'Kecamatan',
                              prefixIcon: Icons.map_outlined,
                              isDark: isDark,
                              accentColor: accentColor,
                              hintText:
                                  _selectedMentorRegency == null
                                      ? 'Pilih kabupaten/kota dulu'
                                      : 'Pilih kecamatan',
                            ),
                            items:
                                mentorDistrictOptions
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
                                mentorDistrictOptions.isEmpty
                                    ? null
                                    : (val) {
                                      setState(() {
                                        _selectedMentorDistrict = val;
                                      });
                                    },
                            validator:
                                (val) =>
                                    val == null || val.isEmpty
                                        ? 'Kecamatan wajib dipilih'
                                        : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _mentorAddressDetailController,
                            maxLines: 2,
                            style: fieldTextStyle,
                            decoration: _buildInputDecoration(
                              labelText: 'Detail Alamat',
                              prefixIcon: Icons.home_outlined,
                              isDark: isDark,
                              accentColor: accentColor,
                              hintText: 'Nagari, jorong, atau jalan',
                            ),
                          ),
                          _buildSectionHeader(
                            '2. Fokus Bimbingan',
                            accentColor,
                          ),
                          TextFormField(
                            controller: _expertiseController,
                            style: fieldTextStyle,
                            decoration: _buildInputDecoration(
                              labelText: 'Bidang Keahlian',
                              hintText: 'Tahfidz, tahsin, fikih...',
                              prefixIcon: Icons.psychology_outlined,
                              isDark: isDark,
                              accentColor: accentColor,
                            ),
                          ),
                        ],

                        SizedBox(height: isCompact ? 20 : 12),
                        if (isCompact) ...[
                          _buildSubmitButton(
                            accentColor: accentColor,
                            isCompact: isCompact,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              if (!isCompact) ...[
                const SizedBox(height: 16),
                _buildSubmitButton(
                  accentColor: accentColor,
                  isCompact: isCompact,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class PhoneAutoFormatter extends TextInputFormatter {
  const PhoneAutoFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var raw = newValue.text.replaceAll(RegExp(r'[^0-9+]'), '');

    if (raw.startsWith('+')) {
      raw = raw.substring(1);
    }

    if (raw.startsWith('0')) {
      raw = '62${raw.substring(1)}';
    } else if (!raw.startsWith('62')) {
      raw = '62$raw';
    }

    String formatted = '+$raw';

    if (raw.length > 4) {
      final head = raw.substring(0, 2);
      final mid = raw.substring(2, raw.length >= 5 ? 5 : raw.length);
      final tail = raw.length > 5 ? raw.substring(5) : '';
      formatted = '+$head $mid${tail.isNotEmpty ? ' $tail' : ''}';
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
