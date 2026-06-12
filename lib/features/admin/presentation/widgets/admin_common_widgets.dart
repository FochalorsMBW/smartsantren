import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/theme/app_colors.dart';
import '../../../../core/widgets/solarium_avatar.dart';
import '../../../../core/widgets/solarium_card.dart';
import '../../../../core/widgets/solarium_date_picker.dart';
import '../../../../core/widgets/solarium_route.dart';
import '../../../../core/widgets/solarium_toast.dart';
import 'surah_picker_sheet.dart';
import 'west_sumatra_regions.dart';
import '../pages/edit_mentor_screen.dart';

/// Simple data holder for a single personalia field
class AdminField {
  final IconData icon;
  final String label;
  final String? value;
  final String key; // map key for editing (empty = read-only)
  final bool isMentor;

  const AdminField(
    this.icon,
    this.label,
    this.value, {
    this.key = '',
    this.isMentor = false,
  });
}

/// A premium, expandable card for displaying user personalia (Santri or Mentor)
class AdminPersonaliaCard extends StatefulWidget {
  final bool isDark;
  final Color accentColor;
  final String? avatarUrl;
  final SolariumAvatarRole avatarRole;
  final SolariumAvatarGender avatarGender;
  final String name;
  final String subtitle;
  final Color subtitleColor;
  final List<AdminField> fields;
  final bool initiallyExpanded;
  final String? mentorName;
  final void Function(Map<String, String>)? onSave;
  final VoidCallback? onTransfer;

  const AdminPersonaliaCard({
    super.key,
    required this.isDark,
    required this.accentColor,
    required this.avatarUrl,
    this.avatarRole = SolariumAvatarRole.neutral,
    this.avatarGender = SolariumAvatarGender.unknown,
    required this.name,
    required this.subtitle,
    required this.subtitleColor,
    required this.fields,
    this.initiallyExpanded = false,
    this.mentorName,
    this.onSave,
    this.onTransfer,
  });

  @override
  State<AdminPersonaliaCard> createState() => _AdminPersonaliaCardState();
}

class _AdminPersonaliaCardState extends State<AdminPersonaliaCard> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  void _openEditSheet(BuildContext ctx) {
    final editable = widget.fields.where((f) => f.key.isNotEmpty).toList();
    if (editable.isEmpty) return;

    final isMentor = widget.subtitle.toLowerCase().contains('mentor');

    if (isMentor) {
      pushSolariumPage(
        ctx,
        EditMentorScreen(
          name: widget.name,
          accentColor: widget.accentColor,
          isDark: widget.isDark,
          fields: editable,
          onSave: (updated) {
            widget.onSave?.call(updated);
          },
        ),
      );
    } else {
      AppPopup.sheet(
        ctx,
        builder:
            (sheetCtx) => SolariumCard(
              margin: EdgeInsets.zero,
              borderRadius: 28,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              enableBlur: true,
              blurSigma: 18,
              glassVariant: SolariumGlassVariant.modal,
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AdminEditSheet(
                      name: widget.name,
                      accentColor: widget.accentColor,
                      isDark: widget.isDark,
                      fields: editable,
                      onSave: widget.onSave,
                    ),
                  ],
                ),
              ),
            ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cc = widget.accentColor;
    final isDark = widget.isDark;

    return GestureDetector(
      onTap: () {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _expanded = !_expanded);
        });
      },
      behavior: HitTestBehavior.opaque,
      child: SolariumCard(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        enableBlur: false,
        glassVariant: SolariumGlassVariant.panel,
        borderRadius: 22,
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: cc.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child: SolariumAvatar(
                    size: 44,
                    name: widget.name,
                    photoUrl: widget.avatarUrl,
                    isDark: isDark,
                    accentColor: cc,
                    role: widget.avatarRole,
                    gender: widget.avatarGender,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.name,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      Text(
                        widget.subtitle,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: widget.subtitleColor,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 250),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: Colors.grey,
                      ),
                    ),
                    onPressed: () {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) setState(() => _expanded = !_expanded);
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
            if (_expanded)
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Column(
                  children: [
                    _buildStructuredSection(
                      'Informasi Dasar',
                      widget.fields.take(3).toList(),
                      isDark,
                    ),
                    const SizedBox(height: 16),
                    _buildStructuredSection(
                      'Kontak & Keluarga',
                      widget.fields.skip(3).take(3).toList(),
                      isDark,
                    ),
                    const SizedBox(height: 16),
                    _buildStructuredSection('Status & Pembinaan', [
                      ...widget.fields.skip(6),
                      if (widget.mentorName != null)
                        AdminField(
                          Icons.verified_user_outlined,
                          'Mentor Binaan',
                          widget.mentorName,
                          isMentor: true,
                        ),
                    ], isDark),
                    if (widget.onTransfer != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 20, bottom: 4),
                        child: SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: widget.onTransfer,
                            icon: const Icon(
                              Icons.swap_horiz_rounded,
                              size: 18,
                            ),
                            label: Text(
                              'Transfer Mentor',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: widget.accentColor,
                              side: BorderSide(
                                color: widget.accentColor.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStructuredSection(
    String title,
    List<AdminField> fields,
    bool isDark,
  ) {
    if (fields.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 12,
              decoration: BoxDecoration(
                color: widget.accentColor.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: Colors.grey,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 12,
          children: fields.map((f) => _buildGridItem(f, isDark)).toList(),
        ),
      ],
    );
  }

  Widget _buildGridItem(AdminField f, bool isDark) {
    final bool isEmpty = f.value == null || f.value == '-' || f.value!.isEmpty;
    final String displayValue = isEmpty ? 'Belum diisi' : f.value!;
    final Color textColor =
        isEmpty
            ? Colors.grey.withValues(alpha: 0.6)
            : (isDark ? Colors.white : Colors.black87);

    return SizedBox(
      width: 140,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(f.icon, size: 10, color: Colors.grey),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  f.label,
                  style: const TextStyle(fontSize: 8, color: Colors.grey),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              if (f.isMentor && !isEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Icon(
                    Icons.verified,
                    size: 10,
                    color: widget.accentColor,
                  ),
                ),
              Expanded(
                child: Text(
                  displayValue,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: isEmpty ? FontWeight.w400 : FontWeight.w700,
                    color: textColor,
                    fontStyle: isEmpty ? FontStyle.italic : FontStyle.normal,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isEmpty && f.key.isNotEmpty)
                GestureDetector(
                  onTap: () => _openEditSheet(context),
                  child: Icon(
                    Icons.edit_note_rounded,
                    size: 14,
                    color: widget.accentColor.withValues(alpha: 0.5),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class AdminEditSheet extends StatefulWidget {
  final String name;
  final Color accentColor;
  final bool isDark;
  final List<AdminField> fields;
  final void Function(Map<String, String>)? onSave;

  const AdminEditSheet({
    super.key,
    required this.name,
    required this.accentColor,
    required this.isDark,
    required this.fields,
    this.onSave,
  });

  @override
  State<AdminEditSheet> createState() => AdminEditSheetState();
}

class AdminEditSheetState extends State<AdminEditSheet> {
  late Map<String, TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final f in widget.fields)
        f.key: TextEditingController(
          text:
              f.key == 'gender'
                  ? (f.value == 'P' ? 'Perempuan' : 'Laki-laki')
                  : ((f.value == null || f.value == '-') ? '' : f.value),
        ),
    };
    _sanitizeRegionControllers();
  }

  void _sanitizeRegionControllers() {
    final regionNames = westSumatraRegions.map((region) => region.name);
    final regencyController = _controllers['regency'];
    if (regencyController != null &&
        !regionNames.contains(regencyController.text)) {
      regencyController.clear();
    }

    final districtController = _controllers['district'];
    if (districtController != null &&
        !westSumatraDistrictsFor(
          regencyController?.text,
        ).contains(districtController.text)) {
      districtController.clear();
    }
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

  void _adjustEntryYear(String key, int delta) {
    final currentYear = DateTime.now().year;
    final controller = _controllers[key]!;
    final current = int.tryParse(controller.text.trim()) ?? currentYear;
    final next = (current + delta).clamp(1900, currentYear);
    setState(() => controller.text = next.toString());
  }

  String _normalizedEntryYear(String key) {
    final currentYear = DateTime.now().year;
    final controller = _controllers[key]!;
    final current = int.tryParse(controller.text.trim()) ?? currentYear;
    final normalized = current.clamp(1900, currentYear);
    controller.text = normalized.toString();
    return normalized.toString();
  }

  Map<String, String> _collectResult() {
    final result = <String, String>{};
    for (final f in widget.fields) {
      final value = _controllers[f.key]!.text.trim();
      if (value.isEmpty) continue;
      result[f.key] =
          f.key == 'gender'
              ? (value == 'Perempuan' ? 'P' : 'L')
              : f.key == 'tahunMasuk'
              ? _normalizedEntryYear(f.key)
              : value;
    }

    final hasStructuredAddress =
        _controllers.containsKey('regency') ||
        _controllers.containsKey('district') ||
        _controllers.containsKey('address_detail');
    if (hasStructuredAddress) {
      final regency = _controllers['regency']?.text.trim() ?? '';
      final district = _controllers['district']?.text.trim() ?? '';
      final detail = _controllers['address_detail']?.text.trim() ?? '';
      final hasAddressValue =
          regency.isNotEmpty || district.isNotEmpty || detail.isNotEmpty;
      if (hasAddressValue) {
        result['province'] = westSumatraProvinceName;
        if (regency.isNotEmpty) result['regency'] = regency;
        if (district.isNotEmpty) result['district'] = district;
        if (detail.isNotEmpty) result['address_detail'] = detail;
        final addressParts = [
          detail,
          district,
          regency,
          westSumatraProvinceName,
        ].where((part) => part.isNotEmpty);
        final address = addressParts.join(', ');
        result['address'] = address;
        result['alamat'] = address;
      }
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final cc = widget.accentColor;
    final isDark = widget.isDark;
    final maxFieldsHeight = (MediaQuery.sizeOf(context).height * 0.56).clamp(
      260.0,
      460.0,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Edit Personalia',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w900,
              fontSize: 21,
              color: isDark ? Colors.white : Colors.black87,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 4,
            children: [
              Text(
                widget.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: cc,
                ),
              ),
              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: Colors.grey,
                  shape: BoxShape.circle,
                ),
              ),
              Text(
                'Perbarui informasi data diri',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: isDark ? Colors.white38 : Colors.black38,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxFieldsHeight.toDouble()),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                children:
                    widget.fields.map((f) {
                      if (f.key == 'dob') {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: TextField(
                            controller: _controllers[f.key],
                            readOnly: true,
                            onTap:
                                () =>
                                    _selectDate(context, _controllers[f.key]!),
                            decoration: _buildInputDecoration(
                              f,
                              cc,
                              hintText: 'Pilih Tanggal',
                            ),
                            style: GoogleFonts.plusJakartaSans(fontSize: 14),
                          ),
                        );
                      }

                      if (f.key == 'target') {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: TextField(
                            controller: _controllers[f.key],
                            readOnly: true,
                            onTap: () {
                              AppPopup.sheet(
                                context,
                                builder:
                                    (pickerCtx) => SurahPickerSheet(
                                      initialValue: _controllers[f.key]!.text,
                                      onSelected: (val) {
                                        setState(() {
                                          _controllers[f.key]!.text = val;
                                        });
                                      },
                                      accentColor: cc,
                                      isDark: isDark,
                                    ),
                              );
                            },
                            decoration: _buildInputDecoration(
                              f,
                              cc,
                              hintText: 'Pilih Surah',
                            ).copyWith(
                              suffixIcon: Icon(
                                Icons.arrow_drop_down_circle_outlined,
                                color: cc.withValues(alpha: 0.5),
                                size: 20,
                              ),
                            ),
                            style: GoogleFonts.plusJakartaSans(fontSize: 14),
                          ),
                        );
                      }

                      if (f.key == 'regency') {
                        final regionOptions =
                            westSumatraRegions
                                .map((region) => region.name)
                                .toList();
                        final currentVal = _controllers[f.key]!.text;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: DropdownButtonFormField<String>(
                            initialValue:
                                regionOptions.contains(currentVal)
                                    ? currentVal
                                    : null,
                            isExpanded: true,
                            items:
                                regionOptions
                                    .map(
                                      (region) => DropdownMenuItem(
                                        value: region,
                                        child: Text(
                                          region,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                            onChanged: (val) {
                              setState(() {
                                _controllers[f.key]!.text = val ?? '';
                                final districtController =
                                    _controllers['district'];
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
                            dropdownColor:
                                isDark ? const Color(0xFF1E1E1E) : Colors.white,
                          ),
                        );
                      }

                      if (f.key == 'district') {
                        final districtOptions = westSumatraDistrictsFor(
                          _controllers['regency']?.text,
                        );
                        final currentVal = _controllers[f.key]!.text;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: DropdownButtonFormField<String>(
                            initialValue:
                                districtOptions.contains(currentVal)
                                    ? currentVal
                                    : null,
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
                            dropdownColor:
                                isDark ? const Color(0xFF1E1E1E) : Colors.white,
                          ),
                        );
                      }

                      if (f.key == 'gender' ||
                          f.key == 'residency' ||
                          f.key == 'employment_status') {
                        final List<String> opts =
                            f.key == 'gender'
                                ? ['Laki-laki', 'Perempuan']
                                : f.key == 'residency'
                                ? ['Mukim', 'Non-Mukim']
                                : ['Tetap', 'Honorer', 'Relawan'];

                        final currentVal = _controllers[f.key]!.text;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: DropdownButtonFormField<String>(
                            initialValue:
                                opts.contains(currentVal) ? currentVal : null,
                            items:
                                opts
                                    .map(
                                      (o) => DropdownMenuItem(
                                        value: o,
                                        child: Text(
                                          f.key == 'residency' && o == 'Mukim'
                                              ? 'Mukim (Asrama)'
                                              : o,
                                        ),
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
                            dropdownColor:
                                isDark ? const Color(0xFF1E1E1E) : Colors.white,
                          ),
                        );
                      }

                      if (f.key == 'tahunMasuk') {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: TextField(
                            controller: _controllers[f.key],
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                            ],
                            decoration: _buildInputDecoration(f, cc).copyWith(
                              suffixIcon: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  InkWell(
                                    onTap: () => _adjustEntryYear(f.key, 1),
                                    child: Icon(
                                      Icons.keyboard_arrow_up,
                                      size: 18,
                                      color: cc,
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => _adjustEntryYear(f.key, -1),
                                    child: Icon(
                                      Icons.keyboard_arrow_down,
                                      size: 18,
                                      color: cc,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            style: GoogleFonts.plusJakartaSans(fontSize: 14),
                          ),
                        );
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: TextField(
                          controller: _controllers[f.key],
                          maxLines: f.key == 'address_detail' ? 2 : 1,
                          decoration: _buildInputDecoration(f, cc),
                          style: GoogleFonts.plusJakartaSans(fontSize: 14),
                        ),
                      );
                    }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            height: 54,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [cc, cc.withValues(alpha: 0.8)],
              ),
              boxShadow: [
                BoxShadow(
                  color: cc.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: () {
                final result = _collectResult();
                widget.onSave?.call(result);
                HapticFeedback.mediumImpact();
                SolariumToast.showSuccess(
                  context,
                  'Data telah diperbarui',
                  fromTop: true,
                );
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
                padding: EdgeInsets.zero,
              ),
              child: Text(
                'Simpan Perubahan',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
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
      labelStyle: GoogleFonts.plusJakartaSans(
        color: widget.isDark ? Colors.white70 : Colors.black54,
        fontSize: 14,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.2,
      ),
      hintText: hintText,
      hintStyle: GoogleFonts.plusJakartaSans(
        color: (widget.isDark ? Colors.white : Colors.black).withValues(
          alpha: 0.2,
        ),
        fontSize: 13,
      ),
      prefixIcon: Icon(f.icon, size: 18, color: cc.withValues(alpha: 0.7)),
      filled: true,
      fillColor: AppColors.surfaceControl(widget.isDark),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: AppColors.border(widget.isDark),
          width: 1.2,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: cc.withValues(alpha: 0.5), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      floatingLabelStyle: GoogleFonts.plusJakartaSans(
        color: cc,
        fontWeight: FontWeight.w800,
        fontSize: 14,
      ),
    );
  }
}

class PulseStatusChip extends StatefulWidget {
  final bool isDark;
  final String label;
  final VoidCallback? onTap;
  final Color? accentColor;

  const PulseStatusChip({
    super.key,
    required this.isDark,
    this.label = 'Aktif',
    this.onTap,
    this.accentColor,
  });

  @override
  State<PulseStatusChip> createState() => _PulseStatusChipState();
}

class _PulseStatusChipState extends State<PulseStatusChip>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _opacity = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chipColor = widget.accentColor ?? Colors.green;
    return GestureDetector(
      onTap: widget.onTap,
      child: FadeTransition(
        opacity: _opacity,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: chipColor.withValues(alpha: widget.isDark ? 0.15 : 0.08),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: chipColor.withValues(alpha: 0.1),
                blurRadius: 4,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Text(
            widget.label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color:
                  widget.accentColor ??
                  (widget.isDark ? Colors.greenAccent : Colors.green.shade800),
            ),
          ),
        ),
      ),
    );
  }
}
