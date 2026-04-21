import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// "Solarium" Design System — A glass room filled with warm light.
/// Inspired by iOS 17 glassmorphism with warm amber, cream, and gold tints.
class AppTheme {
  AppTheme._();
  static const Duration durationNormal = Duration(milliseconds: 220);

  // ─── Solarium Palette ───────────────────────────────────────────────────
  static const Color deepGreen = Color(0xFF1B5E20);
  static const Color solarGreen = Color(0xFF2E7D32);
  static const Color warmAmber = Color(0xFFF59E0B);
  static const Color softSand = Color(0xFFFDFCFB); // Fresh white base
  static const Color mintWhite = Color(0xFFF0FDF4); // Soft mint tint
  static const Color iceWhite = Color(0xFFF8FAFC); // Cool white base
  static const Color charcoal = Color(0xFF1C1917);
  static const Color slateDark = Color(0xFF292524); // Card dark bg

  // ─── Light Theme (Solarium) ─────────────────────────────────────────────
  static ThemeData get light {
    final base = ColorScheme.fromSeed(
      seedColor: deepGreen,
      brightness: Brightness.light,
    ).copyWith(
      surface: softSand,
      surfaceContainerHighest: mintWhite,
      onSurface: const Color(0xFF1C1917),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: base,
      scaffoldBackgroundColor: iceWhite, // Soft achromatic white
      // Use GoogleFonts WITHOUT a Material2 base to ensure all TextStyles
      // have inherit: true, avoiding TextStyle.lerp() failures in AnimatedTheme.
      textTheme: GoogleFonts.plusJakartaSansTextTheme().apply(
        bodyColor: const Color(0xFF1C1917),
        displayColor: const Color(0xFF1C1917),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF1C1917),
        elevation: 0,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF1C1917),
          letterSpacing: -0.3,
        ).copyWith(inherit: true), // ensure safe lerp on theme switch
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white.withValues(alpha: 0.7),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: deepGreen.withValues(alpha: 0.15),
        labelTextStyle: WidgetStateProperty.all(
          GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: deepGreen,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: deepGreen, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }

  // ─── Dark Theme (Solarium Night) ────────────────────────────────────────
  static ThemeData get dark {
    final base = ColorScheme.fromSeed(
      seedColor: deepGreen,
      brightness: Brightness.dark,
    ).copyWith(
      surface: slateDark,
      surfaceContainerHighest: const Color(0xFF3C3530),
      onSurface: const Color(0xFFF5F0E8),
      primary: const Color(0xFF81C784), // Lighter green for dark
      onPrimary: charcoal,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: base,
      scaffoldBackgroundColor: charcoal,
      // Use GoogleFonts WITHOUT a Material2 base to ensure all TextStyles
      // have inherit: true, avoiding TextStyle.lerp() failures in AnimatedTheme.
      textTheme: GoogleFonts.plusJakartaSansTextTheme().apply(
        bodyColor: const Color(0xFFF5F0E8),
        displayColor: const Color(0xFFF5F0E8),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFFF5F0E8),
        elevation: 0,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: const Color(0xFFF5F0E8),
          letterSpacing: -0.3,
        ).copyWith(inherit: true), // ensure safe lerp on theme switch
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: slateDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: Colors.greenAccent.withValues(alpha: 0.2),
        labelTextStyle: WidgetStateProperty.all(
          GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF3C3530).withValues(alpha: 0.8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF57534E)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF57534E)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF81C784), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }
}
