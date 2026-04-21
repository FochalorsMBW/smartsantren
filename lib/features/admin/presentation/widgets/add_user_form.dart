import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'surah_picker_sheet.dart';
import '../../../auth/data/models/user_model.dart';
import '../cubit/admin_cubit.dart';
import '../../../../core/widgets/solarium_card.dart';
import '../../../../core/widgets/solarium_toast.dart';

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

  // New Mentor Controllers
  final _nipController = TextEditingController();
  final _pobController = TextEditingController();
  final _dobController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _addressController = TextEditingController();
  final _expertiseController = TextEditingController();
  final _educationController = TextEditingController();
  final _certificationController = TextEditingController();
  final _positionController = TextEditingController();
  final _quotaController = TextEditingController(text: '10');

  // New Santri Controllers
  final _santriNikController = TextEditingController();
  final _santriPobController = TextEditingController();
  final _santriDobController = TextEditingController();
  final _santriAddressController = TextEditingController();
  final _santriHpController = TextEditingController();
  final _santriWaliController = TextEditingController();
  final _santriTahunMasukController = TextEditingController(
    text: DateTime.now().year.toString(),
  );

  late UserRole _selectedRole;
  String _selectedGender = 'Laki-laki';
  String _residency = 'Mukim';
  String _employmentType = 'Mentor'; // New Selection: Mentor or Ustadz
  String _employmentStatus = 'Tetap'; // 'Tetap', 'Honorer', 'Relawan'

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _targetController.dispose();
    _nipController.dispose();
    _pobController.dispose();
    _dobController.dispose();
    _whatsappController.dispose();
    _addressController.dispose();
    _expertiseController.dispose();
    _educationController.dispose();
    _certificationController.dispose();
    _positionController.dispose();
    _quotaController.dispose();
    _santriNikController.dispose();
    _santriPobController.dispose();
    _santriDobController.dispose();
    _santriAddressController.dispose();
    _santriHpController.dispose();
    _santriWaliController.dispose();
    _santriTahunMasukController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final emailVal = _emailController.text.trim();

      Map<String, String> personalia = {};
      if (_selectedRole == UserRole.mentor) {
        personalia = {
          'gender': _selectedGender == 'Laki-laki' ? 'L' : 'P',
          'nip': _nipController.text.trim(),
          'pob': _pobController.text.trim(),
          'dob': _dobController.text.trim(),
          'whatsapp': _whatsappController.text.trim(),
          'address': _addressController.text.trim(),
          'residency': _residency,
          'status_kepegawaian': _employmentType, // Mentor / Ustadz
          'expertise': _expertiseController.text.trim(),
          'education': _educationController.text.trim(),
          'certification': _certificationController.text.trim(),
          'employment_status': _employmentStatus, // Tetap / Honorer / Relawan
          'position': _positionController.text.trim(),
          'quota': _quotaController.text.trim(),
        };
      } else if (_selectedRole == UserRole.santri) {
        personalia = {
          'pob': _santriPobController.text.trim(),
          'dob': _santriDobController.text.trim(),
          'alamat': _santriAddressController.text.trim(),
          'hp': _santriHpController.text.trim(),
          'wali': _santriWaliController.text.trim(),
          'tahunMasuk': _santriTahunMasukController.text.trim(),
          'gender': _selectedGender == 'Laki-laki' ? 'L' : 'P',
        };
      }

      final newUser = UserModel(
        id: context.read<AdminCubit>().repository.generateNextId(_selectedRole),
        name: _selectedRole == UserRole.mentor
            ? '${_selectedGender == 'Laki-laki' ? 'Ust. ' : 'Usth. '}${_nameController.text.trim()}'
            : _nameController.text.trim(),
        email: _selectedRole == UserRole.santri
            ? null
            : (emailVal.isEmpty ? null : emailVal),
        role: _selectedRole,
        personalia: personalia,
      );

      final initialTarget = _selectedRole == UserRole.santri
          ? _targetController.text.trim()
          : null;

      context.read<AdminCubit>().addUser(newUser, initialTarget: initialTarget);

      HapticFeedback.mediumImpact();
      SolariumToast.showSuccess(
        context,
        '${newUser.name} berhasil didaftarkan',
      );
      Navigator.of(context).pop();
    }
  }

  Future<void> _selectDate(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 10)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF1B5E20),
              primary: const Color(0xFF1B5E20),
              onPrimary: Colors.white,
              surface: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              onSurface: isDark ? Colors.white : Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        controller.text = "${picked.day}/${picked.month}/${picked.year}";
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
        color: isDark ? Colors.white24 : Colors.black26,
        fontSize: 13,
      ),
      prefixIcon: Icon(prefixIcon, color: accentColor, size: 20),
      labelStyle: GoogleFonts.plusJakartaSans(
        color: isDark ? Colors.white70 : Colors.black54,
        fontSize: 14,
      ),
      filled: true,
      fillColor: isDark
          ? Colors.white.withValues(alpha: 0.05)
          : Colors.white.withValues(alpha: 0.4),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: isDark ? Colors.white12 : Colors.white.withValues(alpha: 0.6),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: isDark ? Colors.white10 : Colors.white.withValues(alpha: 0.3),
        ),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final deepGreen = const Color(0xFF1B5E20);
    final accentColor = isDark ? Colors.greenAccent : deepGreen;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 600,
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: SolariumCard(
          padding: const EdgeInsets.all(32),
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
                          'Pendaftaran Akun Baru',
                          style: GoogleFonts.plusJakartaSans(
                            color: accentColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          'Silakan lengkapi data kredensial berikut.',
                          style: GoogleFonts.plusJakartaSans(
                            color: isDark ? Colors.white38 : Colors.black38,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_selectedRole != UserRole.santri) ...[
                          TextFormField(
                            controller: _nameController,
                            style: GoogleFonts.plusJakartaSans(fontSize: 14),
                            decoration: _buildInputDecoration(
                              labelText: _selectedRole == UserRole.santri
                                  ? 'Nama Lengkap'
                                  : 'Nama Lengkap & Gelar',
                              hintText: _selectedRole == UserRole.santri
                                  ? 'Ahmad Syafiq'
                                  : 'Ahmad Syafiq, S.Pd.I.',
                              prefixIcon: Icons.person_outline,
                              isDark: isDark,
                              accentColor: accentColor,
                              prefixText: _selectedRole == UserRole.mentor
                                  ? (_selectedGender == 'Laki-laki'
                                      ? 'Ust. '
                                      : 'Usth. ')
                                  : null,
                            ),
                            validator: (val) => val == null || val.isEmpty
                                ? 'Nama wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 16),
                        ],

                        DropdownButtonFormField<UserRole>(
                          value: _selectedRole,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                          dropdownColor:
                              isDark ? const Color(0xFF1E1E1E) : Colors.white,
                          decoration: _buildInputDecoration(
                            labelText: 'Tipe Akses / Peran',
                            prefixIcon: Icons.badge_outlined,
                            isDark: isDark,
                            accentColor: accentColor,
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: UserRole.santri,
                              child: Text('Santri'),
                            ),
                            DropdownMenuItem(
                              value: UserRole.mentor,
                              child: Text('Mentor (Ustadz)'),
                            ),
                            DropdownMenuItem(
                              value: UserRole.admin,
                              child: Text('Administrator'),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedRole = val);
                            }
                          },
                        ),
                        const SizedBox(height: 16),

                        // -- Common Gender Selection --
                        Text(
                          'Jenis Kelamin',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: isDark ? Colors.white60 : Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<String>(
                            segments: const [
                              ButtonSegment(
                                value: 'Laki-laki',
                                label: Text('Laki-laki'),
                                icon: Icon(Icons.person, size: 16),
                              ),
                              ButtonSegment(
                                value: 'Perempuan',
                                label: Text('Perempuan'),
                                icon: Icon(Icons.person_3, size: 16),
                              ),
                            ],
                            selected: {_selectedGender},
                            onSelectionChanged: (val) =>
                                setState(() => _selectedGender = val.first),
                            style: SegmentedButton.styleFrom(
                              selectedBackgroundColor: accentColor.withValues(
                                alpha: 0.1,
                              ),
                              selectedForegroundColor: accentColor,
                              textStyle: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              side: BorderSide(
                                color: isDark ? Colors.white12 : Colors.black12,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        if (_selectedRole != UserRole.santri) ...[
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: GoogleFonts.plusJakartaSans(fontSize: 14),
                            decoration: _buildInputDecoration(
                              labelText: 'Alamat Email',
                              prefixIcon: Icons.email_outlined,
                              isDark: isDark,
                              accentColor: accentColor,
                            ),
                            validator: (val) {
                              if (val == null || val.isEmpty) {
                                return 'Email wajib diisi';
                              }
                              if (!val.contains('@')) {
                                return 'Format email salah';
                              }
                              return null;
                            },
                          ),
                        ],

                        if (_selectedRole == UserRole.santri) ...[
                          TextFormField(
                            controller: _targetController,
                            readOnly: true,
                            onTap: () {
                              AppPopup.sheet(
                                context,
                                builder: (ctx) => SurahPickerSheet(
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
                            style: GoogleFonts.plusJakartaSans(fontSize: 14),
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
                          ),
                          _buildSectionHeader('1. Data Utama', accentColor),
                          TextFormField(
                            controller: _nameController,
                            style: GoogleFonts.plusJakartaSans(fontSize: 14),
                            decoration: _buildInputDecoration(
                              labelText: 'Nama Lengkap Santri',
                              prefixIcon: Icons.person_outline,
                              isDark: isDark,
                              accentColor: accentColor,
                              hintText: 'Ahmad Syafiq',
                            ),
                            validator: (val) => val == null || val.isEmpty
                                ? 'Nama wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: TextFormField(
                                  controller: _santriPobController,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                  ),
                                  decoration: _buildInputDecoration(
                                    labelText: 'Tempat Lahir',
                                    prefixIcon: Icons.location_on_outlined,
                                    isDark: isDark,
                                    accentColor: accentColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: _santriDobController,
                                  readOnly: true,
                                  onTap: () => _selectDate(
                                    context,
                                    _santriDobController,
                                  ),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                  ),
                                  decoration: _buildInputDecoration(
                                    labelText: 'Tgl Lahir',
                                    prefixIcon: Icons.calendar_today_outlined,
                                    isDark: isDark,
                                    accentColor: accentColor,
                                    hintText: 'Pilih Tanggal',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          _buildSectionHeader(
                            '2. Kontak & Keluarga',
                            accentColor,
                          ),
                          TextFormField(
                            controller: _santriHpController,
                            keyboardType: TextInputType.phone,
                            style: GoogleFonts.plusJakartaSans(fontSize: 14),
                            decoration: _buildInputDecoration(
                              labelText: 'Nomor HP Aktif',
                              prefixIcon: Icons.phone_android_outlined,
                              isDark: isDark,
                              accentColor: accentColor,
                              hintText: 'Contoh: +62 812xxxx',
                            ),
                            inputFormatters: const [PhoneAutoFormatter()],
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _santriAddressController,
                            maxLines: 2,
                            style: GoogleFonts.plusJakartaSans(fontSize: 14),
                            decoration: _buildInputDecoration(
                              labelText: 'Alamat Lengkap',
                              prefixIcon: Icons.home_outlined,
                              isDark: isDark,
                              accentColor: accentColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _santriWaliController,
                            style: GoogleFonts.plusJakartaSans(fontSize: 14),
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
                            style: GoogleFonts.plusJakartaSans(fontSize: 14),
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
                                    onTap: () {
                                      int current = int.tryParse(
                                            _santriTahunMasukController.text,
                                          ) ??
                                          DateTime.now().year;
                                      setState(() {
                                        _santriTahunMasukController.text =
                                            (current + 1).toString();
                                      });
                                    },
                                    child: Icon(
                                      Icons.keyboard_arrow_up,
                                      size: 18,
                                      color: accentColor,
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () {
                                      int current = int.tryParse(
                                            _santriTahunMasukController.text,
                                          ) ??
                                          DateTime.now().year;
                                      setState(() {
                                        _santriTahunMasukController.text =
                                            (current - 1).toString();
                                      });
                                    },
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
                        if (_selectedRole == UserRole.mentor) ...[
                          _buildSectionHeader('1. Data Pribadi', accentColor),
                          TextFormField(
                            controller: _nipController,
                            style: GoogleFonts.plusJakartaSans(fontSize: 14),
                            decoration: _buildInputDecoration(
                              labelText: 'NIP / ID Pegawai',
                              prefixIcon: Icons.perm_identity_rounded,
                              isDark: isDark,
                              accentColor: accentColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: TextFormField(
                                  controller: _pobController,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                  ),
                                  decoration: _buildInputDecoration(
                                    labelText: 'Tempat Lahir',
                                    prefixIcon: Icons.location_on_outlined,
                                    isDark: isDark,
                                    accentColor: accentColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: _dobController,
                                  readOnly: true,
                                  onTap: () =>
                                      _selectDate(context, _dobController),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                  ),
                                  decoration: _buildInputDecoration(
                                    labelText: 'Tgl Lahir',
                                    prefixIcon: Icons.calendar_today_outlined,
                                    isDark: isDark,
                                    accentColor: accentColor,
                                    hintText: 'Pilih Tanggal',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          _buildSectionHeader(
                            '2. Kontak & Domisili',
                            accentColor,
                          ),
                          TextFormField(
                            controller: _whatsappController,
                            keyboardType: TextInputType.phone,
                            style: GoogleFonts.plusJakartaSans(fontSize: 14),
                            decoration: _buildInputDecoration(
                              labelText: 'Nomor WhatsApp',
                              prefixIcon: Icons.chat_outlined,
                              isDark: isDark,
                              accentColor: accentColor,
                              hintText: 'Contoh: +62 812xxxx',
                            ),
                            inputFormatters: const [PhoneAutoFormatter()],
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _addressController,
                            maxLines: 2,
                            style: GoogleFonts.plusJakartaSans(fontSize: 14),
                            decoration: _buildInputDecoration(
                              labelText: 'Alamat Lengkap',
                              prefixIcon: Icons.home_outlined,
                              isDark: isDark,
                              accentColor: accentColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            value: _residency,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                            dropdownColor:
                                isDark ? const Color(0xFF1E1E1E) : Colors.white,
                            decoration: _buildInputDecoration(
                              labelText: 'Status Domisili',
                              prefixIcon: Icons.apartment,
                              isDark: isDark,
                              accentColor: accentColor,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'Mukim',
                                child: Text('Mukim (Asrama)'),
                              ),
                              DropdownMenuItem(
                                value: 'Non-Mukim',
                                child: Text('Non-Mukim'),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) setState(() => _residency = val);
                            },
                          ),
                          _buildSectionHeader(
                            '3. Akademik & Keahlian',
                            accentColor,
                          ),
                          TextFormField(
                            controller: _expertiseController,
                            style: GoogleFonts.plusJakartaSans(fontSize: 14),
                            decoration: _buildInputDecoration(
                              labelText: 'Bidang Keahlian',
                              hintText: 'Tahfidz, Fiqh, Bahasa Arab...',
                              prefixIcon: Icons.psychology_outlined,
                              isDark: isDark,
                              accentColor: accentColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _educationController,
                            style: GoogleFonts.plusJakartaSans(fontSize: 14),
                            decoration: _buildInputDecoration(
                              labelText: 'Riwayat Pendidikan',
                              prefixIcon: Icons.school_outlined,
                              isDark: isDark,
                              accentColor: accentColor,
                            ),
                          ),
                          _buildSectionHeader(
                            '4. Status Kepegawaian',
                            accentColor,
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<String>(
                              segments: const [
                                ButtonSegment(
                                  value: 'Mentor',
                                  label: Text('Mentor'),
                                  icon: Icon(Icons.school_outlined, size: 16),
                                ),
                                ButtonSegment(
                                  value: 'Ustadz',
                                  label: Text('Ustadz'),
                                  icon:
                                      Icon(Icons.person_pin_outlined, size: 16),
                                ),
                              ],
                              selected: {_employmentType},
                              onSelectionChanged: (val) =>
                                  setState(() => _employmentType = val.first),
                              style: SegmentedButton.styleFrom(
                                selectedBackgroundColor: accentColor.withValues(
                                  alpha: 0.1,
                                ),
                                selectedForegroundColor: accentColor,
                                textStyle: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                                side: BorderSide(
                                  color:
                                      isDark ? Colors.white12 : Colors.black12,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          TextFormField(
                            controller: _certificationController,
                            style: GoogleFonts.plusJakartaSans(fontSize: 14),
                            decoration: _buildInputDecoration(
                              labelText: 'Sertifikasi / Sanad',
                              hintText: 'Contoh: Sanad Al-Qur\'an 30 Juz',
                              prefixIcon: Icons.verified_user_outlined,
                              isDark: isDark,
                              accentColor: accentColor,
                            ),
                          ),
                          _buildSectionHeader('4. Data Penugasan', accentColor),
                          DropdownButtonFormField<String>(
                            value: _employmentStatus,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                            dropdownColor:
                                isDark ? const Color(0xFF1E1E1E) : Colors.white,
                            decoration: _buildInputDecoration(
                              labelText: 'Status Kepegawaian',
                              prefixIcon: Icons.work_outline,
                              isDark: isDark,
                              accentColor: accentColor,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'Tetap',
                                child: Text('Tetap'),
                              ),
                              DropdownMenuItem(
                                value: 'Honorer',
                                child: Text('Honorer'),
                              ),
                              DropdownMenuItem(
                                value: 'Relawan',
                                child: Text('Relawan'),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _employmentStatus = val);
                              }
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _positionController,
                            style: GoogleFonts.plusJakartaSans(fontSize: 14),
                            decoration: _buildInputDecoration(
                              labelText: 'Jabatan Sekarang',
                              hintText: 'Wali Kelas, Pembina Asrama...',
                              prefixIcon: Icons.workspace_premium_outlined,
                              isDark: isDark,
                              accentColor: accentColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _quotaController,
                            keyboardType: TextInputType.number,
                            style: GoogleFonts.plusJakartaSans(fontSize: 14),
                            decoration: _buildInputDecoration(
                              labelText: 'Maks. Kuota Binaan (Santri)',
                              prefixIcon: Icons.groups_outlined,
                              isDark: isDark,
                              accentColor: accentColor,
                            ),
                          ),
                        ],

                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: accentColor,
                              foregroundColor:
                                  isDark ? Colors.black : Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              elevation: 8,
                              shadowColor: accentColor.withValues(alpha: 0.3),
                            ),
                            onPressed: _submit,
                            icon: const Icon(
                              Icons.how_to_reg_rounded,
                              size: 22,
                            ),
                            label: Text(
                              'Konfirmasi & Daftarkan',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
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
