import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/theme/app_colors.dart';
import 'package:smartsantren/core/theme/app_radius.dart';
import 'package:smartsantren/core/theme/app_typography.dart';
import 'package:smartsantren/core/widgets/solarium_input.dart';

/// Admin-specific UI token aliases.
/// These redirect to the centralized design system tokens for consistency.
class AdminUiTokens {
  AdminUiTokens._();

  static const double surfaceRadius = AppRadius.lg; // 20
  static const double dialogRadius = AppRadius.xl; // 24
  static const double controlRadius = SolariumInputTokens.borderRadius; // 14
  static const double compactRadius = AppRadius.sm; // 12
}

/// Admin display text style — now delegates to [AppTypography].
///
/// Kept for backward compatibility. Prefer using `AppTypography` directly
/// in new code.
TextStyle adminDisplayTextStyle({
  required bool isDark,
  double fontSize = 20,
  FontWeight fontWeight = FontWeight.w800,
  Color? color,
  double letterSpacing = -0.5,
  double? height,
}) {
  return GoogleFonts.plusJakartaSans(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color ?? AppColors.textPrimary(isDark),
    letterSpacing: letterSpacing,
    height: height,
  );
}

InputDecoration adminInputDecoration(
  BuildContext context, {
  String? labelText,
  String? hintText,
  IconData? prefixIcon,
  Widget? suffixIcon,
  String? suffixText,
  Color? accentColor,
  Color? fillColor,
  EdgeInsetsGeometry? contentPadding,
  FloatingLabelBehavior? floatingLabelBehavior,
  TextStyle? labelStyle,
  TextStyle? hintStyle,
  TextStyle? floatingLabelStyle,
}) {
  return solariumInputDecoration(
    context,
    labelText: labelText,
    hintText: hintText,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    suffixText: suffixText,
    accentColor: accentColor,
    fillColor: fillColor,
    contentPadding: contentPadding,
    floatingLabelBehavior: floatingLabelBehavior,
    labelStyle: labelStyle,
    hintStyle: hintStyle,
    borderRadius: AdminUiTokens.controlRadius,
  ).copyWith(floatingLabelStyle: floatingLabelStyle);
}
