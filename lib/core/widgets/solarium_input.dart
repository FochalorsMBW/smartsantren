import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/theme/app_colors.dart';

class SolariumInputTokens {
  SolariumInputTokens._();

  static const double borderRadius = 14;
  static const EdgeInsets contentPadding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 14,
  );
}

InputDecoration solariumInputDecoration(
  BuildContext context, {
  String? labelText,
  String? hintText,
  IconData? prefixIcon,
  Widget? suffixIcon,
  String? prefixText,
  TextStyle? prefixStyle,
  TextStyle? hintStyle,
  TextStyle? labelStyle,
  TextStyle? suffixStyle,
  String? suffixText,
  FloatingLabelBehavior? floatingLabelBehavior,
  EdgeInsetsGeometry? contentPadding,
  Color? accentColor,
  Color? fillColor,
  double borderRadius = SolariumInputTokens.borderRadius,
}) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;
  final highlight = accentColor ?? theme.colorScheme.primary;
  final baseFill = fillColor ?? AppColors.surfaceControl(isDark);
  final baseBorderColor = AppColors.border(isDark);
  final effectivePadding = contentPadding ?? SolariumInputTokens.contentPadding;

  OutlineInputBorder outline(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(borderRadius),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  return InputDecoration(
    labelText: labelText,
    hintText: hintText,
    prefixText: prefixText,
    suffixText: suffixText,
    prefixStyle:
        prefixStyle ??
        GoogleFonts.plusJakartaSans(
          color: highlight,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
    suffixStyle:
        suffixStyle ??
        GoogleFonts.plusJakartaSans(
          color: isDark ? Colors.white54 : Colors.black45,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
    prefixIcon:
        prefixIcon != null
            ? Icon(prefixIcon, color: highlight, size: 20)
            : null,
    suffixIcon: suffixIcon,
    hintStyle:
        hintStyle ??
        GoogleFonts.plusJakartaSans(
          color: isDark ? Colors.white38 : Colors.black38,
          fontSize: 14,
        ),
    labelStyle:
        labelStyle ??
        GoogleFonts.plusJakartaSans(
          color: isDark ? Colors.white70 : Colors.black54,
          fontSize: 14,
        ),
    floatingLabelBehavior: floatingLabelBehavior,
    filled: true,
    fillColor: baseFill,
    border: outline(baseBorderColor),
    enabledBorder: outline(baseBorderColor),
    focusedBorder: outline(highlight, width: 1.5),
    contentPadding: effectivePadding,
  );
}
