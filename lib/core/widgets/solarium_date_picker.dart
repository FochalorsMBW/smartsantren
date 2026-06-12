import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:smartsantren/core/theme/app_colors.dart';

class SolariumDatePicker {
  SolariumDatePicker._();

  static final DateFormat _storageFormat = DateFormat('dd/MM/yyyy');

  static Future<DateTime?> show(
    BuildContext context, {
    required DateTime initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
    String? initialText,
  }) async {
    final theme = Theme.of(context);
    final parsedInitial = tryParse(initialText);
    final safeInitial = clamp(
      parsedInitial ?? initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    return showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _DatePickerSheet(
          initialDate: safeInitial,
          firstDate: firstDate,
          lastDate: lastDate,
          isDark: theme.brightness == Brightness.dark,
          accentColor: theme.colorScheme.primary,
        );
      },
    );
  }

  static DateTime? tryParse(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final text = value.trim();
    final formats = [
      DateFormat('dd/MM/yyyy'),
      DateFormat('d/M/yyyy'),
      DateFormat('yyyy-MM-dd'),
    ];

    for (final format in formats) {
      try {
        return format.parseStrict(text);
      } catch (_) {
        // Try the next known format.
      }
    }

    return null;
  }

  static DateTime clamp(
    DateTime date, {
    required DateTime firstDate,
    required DateTime lastDate,
  }) {
    final normalized = DateTime(date.year, date.month, date.day);
    final min = DateTime(firstDate.year, firstDate.month, firstDate.day);
    final max = DateTime(lastDate.year, lastDate.month, lastDate.day);

    if (normalized.isBefore(min)) {
      return min;
    }
    if (normalized.isAfter(max)) {
      return max;
    }
    return normalized;
  }

  static String format(DateTime date) => _storageFormat.format(date);
}

class _DatePickerSheet extends StatefulWidget {
  const _DatePickerSheet({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.isDark,
    required this.accentColor,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final bool isDark;
  final Color accentColor;

  @override
  State<_DatePickerSheet> createState() => _DatePickerSheetState();
}

class _DatePickerSheetState extends State<_DatePickerSheet> {
  static const double _pickerItemExtent = 46;

  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
  }

  @override
  Widget build(BuildContext context) {
    final textColor = widget.isDark ? Colors.white : Colors.black87;
    final surfaceColor = AppColors.glassModal(widget.isDark);
    final panelColor = AppColors.surfaceControl(widget.isDark);
    final overlayBorderColor = AppColors.border(widget.isDark);
    final selectionTint =
        widget.isDark
            ? AppColors.surfaceRaised(true)
            : widget.accentColor.withValues(alpha: 0.05);
    final localizations = MaterialLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.24),
            blurRadius: 28,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: widget.isDark ? Colors.white24 : Colors.black12,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pilih Tanggal',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color:
                              widget.isDark ? Colors.white60 : Colors.black45,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        localizations.formatFullDate(_selectedDate),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: textColor,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: widget.accentColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: widget.accentColor.withValues(alpha: 0.16),
                    ),
                  ),
                  child: Icon(
                    Icons.calendar_month_rounded,
                    color: widget.accentColor,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            height: 250,
            decoration: BoxDecoration(
              color: panelColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border(widget.isDark)),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                CupertinoTheme(
                  data: CupertinoThemeData(
                    brightness:
                        widget.isDark ? Brightness.dark : Brightness.light,
                    primaryColor: widget.accentColor,
                    textTheme: CupertinoTextThemeData(
                      dateTimePickerTextStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: textColor,
                      ),
                    ),
                  ),
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.date,
                    initialDateTime: _selectedDate,
                    minimumDate: widget.firstDate,
                    maximumDate: widget.lastDate,
                    itemExtent: _pickerItemExtent,
                    onDateTimeChanged: (value) {
                      setState(() {
                        _selectedDate = SolariumDatePicker.clamp(
                          value,
                          firstDate: widget.firstDate,
                          lastDate: widget.lastDate,
                        );
                      });
                    },
                  ),
                ),
                IgnorePointer(
                  child: Container(
                    height: _pickerItemExtent,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: selectionTint,
                      borderRadius: BorderRadius.circular(16),
                      border: Border(
                        top: BorderSide(color: overlayBorderColor),
                        bottom: BorderSide(color: overlayBorderColor),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    'Batal',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      color: widget.isDark ? Colors.white60 : Colors.black45,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, _selectedDate),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.accentColor,
                    foregroundColor:
                        widget.isDark ? Colors.black : Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    'Pilih',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
