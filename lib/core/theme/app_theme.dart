import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
import 'app_radius.dart';

/// "Solarium" Design System — A glass room filled with warm light.
/// Inspired by iOS 17 glassmorphism with warm amber, cream, and gold tints.
///
/// Refactored to use centralized design tokens from:
/// - [AppColors] for color palette
/// - [AppRadius] for border radii
/// - [AppTypography] for text styles
/// - [AppSpacing] for spacing scale
class AppTheme {
  AppTheme._();
  static const Duration durationNormal = Duration(milliseconds: 220);

  // ─── Solarium Palette (legacy aliases — prefer AppColors instead) ────────
  static const Color deepGreen = AppColors.deepGreen;
  static const Color solarGreen = AppColors.solarGreen;
  static const Color warmAmber = AppColors.warmAmber;
  static const Color softSand = AppColors.softSand;
  static const Color mintWhite = AppColors.mintWhite;
  static const Color iceWhite = AppColors.iceWhite;
  static const Color charcoal = AppColors.charcoal;
  static const Color slateDark = AppColors.slateDark;

  // ─── Light Theme (Solarium) ─────────────────────────────────────────────
  static ThemeData light(Color accentColor) {
    final base = ColorScheme.fromSeed(
      seedColor: accentColor,
      brightness: Brightness.light,
    ).copyWith(
      primary: accentColor,
      surface: AppColors.softSand,
      surfaceContainerHighest: AppColors.mintWhite,
      onSurface: AppColors.textPrimaryLight,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: base,
      scaffoldBackgroundColor: AppColors.iceWhite,
      // Use GoogleFonts WITHOUT a Material2 base to ensure all TextStyles
      // have inherit: true, avoiding TextStyle.lerp() failures in AnimatedTheme.
      textTheme: GoogleFonts.plusJakartaSansTextTheme().apply(
        bodyColor: AppColors.textPrimaryLight,
        displayColor: AppColors.textPrimaryLight,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimaryLight,
        elevation: 0,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimaryLight,
          letterSpacing: -0.3,
        ).copyWith(inherit: true), // ensure safe lerp on theme switch
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.surfaceTint(false),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusLg),
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: base.primary.withValues(alpha: 0.15),
        labelTextStyle: WidgetStateProperty.all(
          GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: base.primary,
          foregroundColor: base.onPrimary,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: base.primary,
          foregroundColor: base.onPrimary,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceControl(false),
        border: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide(color: AppColors.border(false)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide(color: AppColors.border(false)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide(color: base.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.surfaceTint(false),
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(alpha: 0.15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: Colors.black.withValues(alpha: 0.08),
            width: 1.5,
          ),
        ),
      ),
    );
  }

  // ─── Dark Theme (Solarium Night) ────────────────────────────────────────
  static ThemeData dark(Color accentColor) {
    final readableAccent = AppColors.readableAccent(accentColor, true);
    final base = ColorScheme.fromSeed(
      seedColor: readableAccent,
      brightness: Brightness.dark,
    ).copyWith(
      primary: readableAccent,
      surface: AppColors.slateDark,
      surfaceContainerHighest: AppColors.warmStone,
      onSurface: AppColors.textPrimaryDark,
      onPrimary: AppColors.onAccent(readableAccent),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: base,
      scaffoldBackgroundColor: AppColors.charcoal,
      // Use GoogleFonts WITHOUT a Material2 base to ensure all TextStyles
      // have inherit: true, avoiding TextStyle.lerp() failures in AnimatedTheme.
      textTheme: GoogleFonts.plusJakartaSansTextTheme().apply(
        bodyColor: AppColors.textPrimaryDark,
        displayColor: AppColors.textPrimaryDark,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimaryDark,
        elevation: 0,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimaryDark,
          letterSpacing: -0.3,
        ).copyWith(inherit: true), // ensure safe lerp on theme switch
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.surfaceCard(true),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusLg),
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: base.primary.withValues(alpha: 0.2),
        labelTextStyle: WidgetStateProperty.all(
          GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: base.primary,
          foregroundColor: base.onPrimary,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceControl(true),
        border: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide(color: AppColors.border(true)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide(color: AppColors.border(true)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide(color: base.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.surfaceRaised(true),
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: Colors.white.withValues(alpha: 0.12),
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
