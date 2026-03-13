import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/admin_common_widgets.dart';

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
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 25)),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.fromSeed(
              seedColor: widget.accentColor,
              primary: widget.accentColor,
              onPrimary: Colors.white,
              surface: widget.isDark ? const Color(0xFF1E1E1E) : Colors.white,
              onSurface: widget.isDark ? Colors.white : Colors.black,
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

  void _showConfirmDialog() {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            backgroundColor:
                widget.isDark ? const Color(0xFF1E1E1E) : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(
              'Konfirmasi Perubahan',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
            ),
            content: Text(
              'Apakah data Ustadz ${widget.name} sudah benar?',
              style: GoogleFonts.plusJakartaSans(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  'Periksa Lagi',
                  style: GoogleFonts.plusJakartaSans(color: Colors.grey),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx); // Pop dialog
                  _handleSave();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.accentColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Sudah Benar',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
    );
  }

  void _handleSave() {
    final result = <String, String>{
      for (final f in widget.fields)
        if (_controllers[f.key]!.text.trim().isNotEmpty)
          f.key: _controllers[f.key]!.text.trim(),
    };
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
          value: opts.contains(currentVal) ? currentVal : null,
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
          borderRadius: BorderRadius.circular(16),
        ),
      );
    }

    if (f.key == 'residency') {
      final List<String> opts = ['Mukim', 'Non-Mukim'];
      final currentVal = _controllers[f.key]!.text;
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: DropdownButtonFormField<String>(
          value: opts.contains(currentVal) ? currentVal : null,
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
          borderRadius: BorderRadius.circular(16),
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
    return InputDecoration(
      labelText: f.label,
      hintText: hintText,
      prefixIcon: Icon(f.icon, size: 20, color: cc),
      filled: true,
      fillColor:
          widget.isDark
              ? Colors.white.withValues(alpha: 0.03)
              : Colors.black.withValues(alpha: 0.02),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: cc, width: 1.5),
      ),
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
