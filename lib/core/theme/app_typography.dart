import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Solarium Design System — Typography Tokens
///
/// Centralized text styles to replace 200+ inline GoogleFonts calls.
/// All styles use Plus Jakarta Sans as the primary typeface.
class AppTypography {
  AppTypography._();

  // ─── Display / Hero ──────────────────────────────────────────────────────

  /// Large display text (hero titles, large numbers)
  /// fontSize: 24, weight: w800, letterSpacing: -0.5
  static TextStyle displayLarge({
    bool isDark = false,
    Color? color,
    double? height,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: color ?? AppColors.textPrimary(isDark),
        letterSpacing: -0.5,
        height: height,
      );

  /// Medium display text (section titles, greeting names)
  /// fontSize: 20, weight: w800, letterSpacing: -0.5
  static TextStyle displayMedium({
    bool isDark = false,
    Color? color,
    double? height,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: color ?? AppColors.textPrimary(isDark),
        letterSpacing: -0.5,
        height: height,
      );

  /// Small display text (card titles, subsection headers)
  /// fontSize: 18, weight: w700
  static TextStyle displaySmall({
    bool isDark = false,
    Color? color,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.textPrimary(isDark),
        letterSpacing: -0.3,
      );

  // ─── Title ───────────────────────────────────────────────────────────────

  /// Title text (app bar, major headers)
  /// fontSize: 17, weight: w700, letterSpacing: -0.3
  static TextStyle titleLarge({
    bool isDark = false,
    Color? color,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.textPrimary(isDark),
        letterSpacing: -0.3,
      );

  /// Medium title (card titles, list headers)
  /// fontSize: 16, weight: w700
  static TextStyle titleMedium({
    bool isDark = false,
    Color? color,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.textPrimary(isDark),
      );

  /// Small title (list item titles)
  /// fontSize: 15, weight: w700
  static TextStyle titleSmall({
    bool isDark = false,
    Color? color,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.textPrimary(isDark),
      );

  // ─── Body ────────────────────────────────────────────────────────────────

  /// Regular body text
  /// fontSize: 14, weight: w500
  static TextStyle bodyMedium({
    bool isDark = false,
    Color? color,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: color ?? AppColors.textPrimary(isDark),
      );

  /// Bold body text (emphasized items)
  /// fontSize: 14, weight: w700
  static TextStyle bodyBold({
    bool isDark = false,
    Color? color,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.textPrimary(isDark),
      );

  /// Small body text (descriptions, subtitles)
  /// fontSize: 13, weight: w500
  static TextStyle bodySmall({
    bool isDark = false,
    Color? color,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: color ?? AppColors.textSecondary(isDark),
      );

  // ─── Label ───────────────────────────────────────────────────────────────

  /// Standard label (buttons, badges)
  /// fontSize: 12, weight: w600
  static TextStyle labelMedium({
    bool isDark = false,
    Color? color,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.textSecondary(isDark),
      );

  /// Small label (badges, metadata)
  /// fontSize: 11, weight: w600
  static TextStyle labelSmall({
    bool isDark = false,
    Color? color,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.textSecondary(isDark),
      );

  /// Section group header (e.g., "DIREKTORI", "PENGATURAN")
  /// fontSize: 10, weight: w700, letterSpacing: 1.5
  static TextStyle sectionGroupHeader({
    bool isDark = false,
    Color? color,
  }) =>
      GoogleFonts.plusJakartaSans(
        color: color ?? AppColors.textCaption(isDark),
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
      );

  // ─── Special ─────────────────────────────────────────────────────────────

  /// Large stat/number text
  /// fontSize: 20, weight: w800
  static TextStyle statValue({
    Color? color,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: color,
      );

  /// Stat label
  /// fontSize: 11, weight: w500
  static TextStyle statLabel({
    bool isDark = false,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 11,
        color: Colors.grey,
        fontWeight: FontWeight.w500,
      );

  /// Greeting salam text (italic)
  /// fontSize: 11, weight: normal, italic
  static TextStyle salam({
    bool isDark = false,
    Color? color,
  }) =>
      GoogleFonts.plusJakartaSans(
        color: color ?? (isDark ? Colors.white70 : Colors.black45),
        fontSize: 11,
        fontStyle: FontStyle.italic,
      );

  /// App brand name in sidebar
  /// fontSize: 20, weight: w800, letterSpacing: -0.5
  static TextStyle brand({
    bool isDark = false,
    Color? color,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.w800,
        fontSize: 20,
        color: color ?? AppColors.textPrimary(isDark),
        letterSpacing: -0.5,
      );
}
