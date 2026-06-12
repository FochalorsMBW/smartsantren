import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/theme/app_colors.dart';
import 'package:smartsantren/core/widgets/solarium_confirm_dialog.dart';
import 'package:smartsantren/core/widgets/solarium_date_picker.dart';
import 'package:smartsantren/core/widgets/solarium_input.dart';
import '../widgets/admin_common_widgets.dart';
import '../widgets/west_sumatra_regions.dart';

class EditMentorScreen extends StatefulWidget {
  final String name;
  final Color accentColor;
  final bool isDark;
  final List<AdminField> fields;
  final Function(Map<String, String>)? onSave;

  const EditMentorScreen({
    super.key,
    required this.name,
    required this.accentColor,
    required this.isDark,
    required this.fields,
    this.onSave,
  });

  @override
  State<EditMentorScreen> createState() => _EditMentorScreenState();
}

class _EditMentorScreenState extends State<EditMentorScreen> {
  late Map<String, TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final f in widget.fields)
        f.key: TextEditingController(
          text: (f.value == null || f.value == '-') ? '' : f.value,
        ),
    };
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _selectDate(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final DateTime? picked = await SolariumDatePicker.show(
      context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 25)),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      initialText: controller.text,
    );
    if (picked != null) {
      setState(() {
        controller.text = SolariumDatePicker.format(picked);
      });
    }
  }

  void _showConfirmDialog() {
    SolariumConfirmDialog.show(
      context,
      title: 'Konfirmasi Perubahan',
      content: 'Apakah data mentor ${widget.name} sudah benar?',
      confirmLabel: 'Sudah Benar',
      cancelLabel: 'Periksa Lagi',
      accentColor: widget.accentColor,
      onConfirm: _handleSave,
    );
  }

  void _handleSave() {
    final result = <String, String>{
      for (final f in widget.fields)
        if (_controllers[f.key]!.text.trim().isNotEmpty)
          f.key:
              f.key == 'gender'
                  ? (_controllers[f.key]!.text.trim() == 'Perempuan'
                      ? 'P'
                      : 'L')
                  : _controllers[f.key]!.text.trim(),
    };
    if (_controllers.containsKey('regency') ||
        _controllers.containsKey('district')) {
      final addressParts = [
        _controllers['address_detail']?.text.trim(),
        _controllers['district']?.text.trim(),
        _controllers['regency']?.text.trim(),
        westSumatraProvinceName,
      ].whereType<String>().where((part) => part.isNotEmpty);
      result['province'] = westSumatraProvinceName;
      result['address'] = addressParts.join(', ');
    }
    widget.onSave?.call(result);
    Navigator.pop(context); // Back to detail
  }

  @override
  Widget build(BuildContext context) {
    final cc = widget.accentColor;
    final isDark = widget.isDark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF121212) : const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: isDark ? Colors.white : Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Edit Data Mentor',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              children: [
                const SizedBox(height: 12),
                _buildHeader(isDark, cc),
                const SizedBox(height: 24),
                ...widget.fields.map((f) => _buildFieldItem(f, isDark, cc)),
                const SizedBox(height: 32),
              ],
            ),
          ),
          _buildStickyFooter(cc),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark, Color cc) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cc.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cc.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: cc.withValues(alpha: 0.2),
            child: Icon(Icons.person_rounded, color: cc),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.name,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  'Perbarui informasi mentor dengan teliti',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldItem(AdminField f, bool isDark, Color cc) {
    if (f.key == 'gender') {
      final List<String> opts = ['Laki-laki', 'Perempuan'];
      final currentVal = _controllers[f.key]!.text;
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: DropdownButtonFormField<String>(
          initialValue: opts.contains(currentVal) ? currentVal : null,
          items:
              opts
                  .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                  .toList(),
          onChanged: (val) {
            setState(() {
              _controllers[f.key]!.text = val ?? '';
            });
          },
          decoration: _buildInputDecoration(f, cc),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: isDark ? Colors.white : Colors.black,
          ),
          dropdownColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(SolariumInputTokens.borderRadius),
        ),
      );
    }

    if (f.key == 'regency') {
      final currentVal = _controllers[f.key]!.text;
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: DropdownButtonFormField<String>(
          initialValue:
              westSumatraRegions.any((region) => region.name == currentVal)
                  ? currentVal
                  : null,
          isExpanded: true,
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
              _controllers[f.key]!.text = val ?? '';
              final districtController = _controllers['district'];
              if (!westSumatraDistrictsFor(
                val,
              ).contains(districtController?.text)) {
                districtController?.clear();
              }
            });
          },
          decoration: _buildInputDecoration(f, cc),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: isDark ? Colors.white : Colors.black,
          ),
          dropdownColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(SolariumInputTokens.borderRadius),
        ),
      );
    }

    if (f.key == 'district') {
      final districtOptions = westSumatraDistrictsFor(
        _controllers['regency']?.text,
      );
      final currentVal = _controllers[f.key]!.text;
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: DropdownButtonFormField<String>(
          initialValue:
              districtOptions.contains(currentVal) ? currentVal : null,
          isExpanded: true,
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
                  : (val) {
                    setState(() {
                      _controllers[f.key]!.text = val ?? '';
                    });
                  },
          decoration: _buildInputDecoration(
            f,
            cc,
            hintText:
                districtOptions.isEmpty
                    ? 'Pilih kabupaten/kota dulu'
                    : 'Pilih kecamatan',
          ),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: isDark ? Colors.white : Colors.black,
          ),
          dropdownColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(SolariumInputTokens.borderRadius),
        ),
      );
    }

    if (f.key == 'dob') {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: InkWell(
          onTap: () => _selectDate(context, _controllers[f.key]!),
          child: IgnorePointer(
            child: TextField(
              controller: _controllers[f.key],
              decoration: _buildInputDecoration(
                f,
                cc,
                hintText: 'Pilih Tanggal',
              ),
              style: GoogleFonts.plusJakartaSans(fontSize: 14),
            ),
          ),
        ),
      );
    }

    if (f.key == 'employment_status') {
      final List<String> opts = ['Tetap', 'Honorer', 'Relawan'];
      final currentVal = _controllers[f.key]!.text;
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: DropdownButtonFormField<String>(
          initialValue: opts.contains(currentVal) ? currentVal : null,
          items:
              opts
                  .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                  .toList(),
          onChanged: (val) {
            setState(() {
              _controllers[f.key]!.text = val ?? '';
            });
          },
          decoration: _buildInputDecoration(f, cc),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: isDark ? Colors.white : Colors.black,
          ),
          dropdownColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(SolariumInputTokens.borderRadius),
        ),
      );
    }

    if (f.key == 'residency') {
      final List<String> opts = ['Mukim', 'Non-Mukim'];
      final currentVal = _controllers[f.key]!.text;
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: DropdownButtonFormField<String>(
          initialValue: opts.contains(currentVal) ? currentVal : null,
          items:
              opts
                  .map(
                    (o) => DropdownMenuItem(
                      value: o,
                      child: Text(o == 'Mukim' ? 'Mukim (Asrama)' : o),
                    ),
                  )
                  .toList(),
          onChanged: (val) {
            setState(() {
              _controllers[f.key]!.text = val ?? '';
            });
          },
          decoration: _buildInputDecoration(f, cc),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: isDark ? Colors.white : Colors.black,
          ),
          dropdownColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(SolariumInputTokens.borderRadius),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: _controllers[f.key],
        decoration: _buildInputDecoration(f, cc),
        style: GoogleFonts.plusJakartaSans(fontSize: 14),
      ),
    );
  }

  InputDecoration _buildInputDecoration(
    AdminField f,
    Color cc, {
    String? hintText,
  }) {
    return solariumInputDecoration(
      context,
      labelText: f.label,
      hintText: hintText,
      prefixIcon: f.icon,
      accentColor: cc,
      fillColor: AppColors.surfaceControl(widget.isDark),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.grey),
    );
  }

  Widget _buildStickyFooter(Color cc) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      decoration: BoxDecoration(
        color:
            widget.isDark ? const Color(0xFF121212) : const Color(0xFFF8F9FA),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton(
          onPressed: _showConfirmDialog,
          style: ElevatedButton.styleFrom(
            backgroundColor: cc,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 0,
          ),
          child: Text(
            'Simpan Perubahan',
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}
