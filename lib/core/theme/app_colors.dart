import 'package:flutter/material.dart';

/// Solarium Design System — Centralized Color Tokens
///
/// All color values used across the app should reference this class
/// instead of hardcoding hex values inline.
class AppColors {
  AppColors._();

  // ─── Base Palette ────────────────────────────────────────────────────────
  static const Color charcoal = Color(0xFF1C1917);
  static const Color slateDark = Color(0xFF292524);
  static const Color stoneDark = Color(0xFF292524);
  static const Color warmStone = Color(0xFF3C3530);

  static const Color softSand = Color(0xFFFDFCFB);
  static const Color mintWhite = Color(0xFFF0FDF4);
  static const Color iceWhite = Color(0xFFF8FAFC);
  static const Color creamWhite = Color(0xFFFFF8E7);
  static const Color warmSand = Color(0xFFFEFCFA);

  // ─── Brand Greens ────────────────────────────────────────────────────────
  static const Color deepGreen = Color(0xFF1B5E20);
  static const Color solarGreen = Color(0xFF2E7D32);
  static const Color emeraldLight = Color(0xFF6EE7B7);
  static const Color emeraldMist = Color(0xFFECFDF5);

  // ─── Accent ──────────────────────────────────────────────────────────────
  static const Color warmAmber = Color(0xFFF59E0B);
  static const Color goldenYellow = Color(0xFFFCD34D);
  static const Color sunsetAmber = Color(0xFFFBBF24);

  // ─── Text Colors ─────────────────────────────────────────────────────────
  static const Color textPrimaryLight = Color(0xFF1C1917);
  static const Color textPrimaryDark = Color(0xFFF5F0E8);
  static const Color textSecondaryLight = Color(0xFF78716C);
  static const Color textSecondaryDark = Color(0xFFA8A29E);

  // ─── Semantic Helpers ────────────────────────────────────────────────────

  /// Primary text color based on brightness
  static Color textPrimary(bool isDark) =>
      isDark ? textPrimaryDark : textPrimaryLight;

  /// Secondary/subtitle text color
  static Color textSecondary(bool isDark) =>
      isDark ? textSecondaryDark : Colors.black54;

  /// Tertiary/hint text color
  static Color textTertiary(bool isDark) =>
      isDark ? Colors.white.withValues(alpha: 0.52) : Colors.black38;

  /// Caption/label text color
  static Color textCaption(bool isDark) =>
      isDark ? Colors.white24 : Colors.black26;

  static const Color _darkCardBase = Color(0xFF282521);
  static const Color _darkRaisedBase = Color(0xFF302C27);
  static const Color _darkControlBase = Color(0xFF24211F);

  /// Most liquid layer for navigation, compact chips, and small popovers.
  static Color glassAmbient(bool isDark) =>
      (isDark ? const Color(0xFF1E1E1E) : Colors.white).withValues(
        alpha: isDark ? 0.72 : 0.74,
      );

  /// Balanced frosted layer for visual dashboard cards.
  static Color glassCard(bool isDark) => (isDark ? _darkCardBase : Colors.white)
      .withValues(alpha: isDark ? 0.88 : 0.84);

  /// More stable layer for directories, lists, and dense panels.
  static Color glassPanel(bool isDark) =>
      (isDark ? _darkCardBase : Colors.white).withValues(
        alpha: isDark ? 0.93 : 0.91,
      );

  /// Focused layer for dialogs, forms, and sheets.
  static Color glassModal(bool isDark) =>
      (isDark ? _darkRaisedBase : Colors.white).withValues(
        alpha: isDark ? 0.97 : 0.96,
      );

  /// Stable input/control fill that keeps text readable.
  static Color surfaceControl(bool isDark) =>
      (isDark ? _darkControlBase : const Color(0xFFF9FAF8)).withValues(
        alpha: isDark ? 0.96 : 0.98,
      );

  /// Default surface aliases kept for existing call sites.
  static Color surfaceCard(bool isDark) => glassPanel(isDark);
  static Color surfaceRaised(bool isDark) => glassPanel(isDark);
  static Color surfaceTint(bool isDark) => glassCard(isDark);
  static Color surfaceSubtle(bool isDark) =>
      isDark ? glassPanel(true) : const Color(0xFFF5F7F5);

  /// Border color for frosted glass cards and containers.
  static Color glassBorder(bool isDark) =>
      isDark
          ? Colors.white.withValues(alpha: 0.16)
          : Colors.black.withValues(alpha: 0.1);

  /// Subtle border for nested glass groups.
  static Color glassBorderSubtle(bool isDark) =>
      isDark
          ? Colors.white.withValues(alpha: 0.1)
          : Colors.black.withValues(alpha: 0.06);

  static Color border(bool isDark) => glassBorder(isDark);
  static Color borderSubtle(bool isDark) => glassBorderSubtle(isDark);

  /// Divider color
  static Color divider(bool isDark) =>
      isDark
          ? Colors.white.withValues(alpha: 0.06)
          : Colors.black.withValues(alpha: 0.06);

  /// Scaffold/page background
  static Color scaffoldBackground(bool isDark) => isDark ? charcoal : iceWhite;

  /// Nav bar background (mobile)
  static Color navBarBackground(bool isDark) => glassAmbient(isDark);

  /// Active icon color on nav bar (when button is accent-colored)
  static Color navBarActiveIcon(bool isDark) => Colors.white;

  /// Inactive icon color on nav bar
  static Color navBarInactiveIcon(bool isDark) =>
      isDark ? Colors.white54 : Colors.black54;

  /// Accent color with opacity for backgrounds
  static Color accentSurface(Color accent, bool isDark) =>
      accent.withValues(alpha: isDark ? 0.12 : 0.08);

  /// Accent color with subtle opacity for borders
  static Color accentBorder(Color accent, bool isDark) =>
      accent.withValues(alpha: isDark ? 0.15 : 0.1);

  /// Accent color adjusted for surfaces where the raw brand preset is too dark.
  static Color readableAccent(Color accent, bool isDark) {
    if (!isDark) return accent;
    final hsl = HSLColor.fromColor(accent);
    return hsl
        .withLightness(hsl.lightness < 0.58 ? 0.62 : hsl.lightness)
        .withSaturation(hsl.saturation < 0.55 ? 0.55 : hsl.saturation)
        .toColor();
  }

  /// Foreground color that remains legible on the resolved accent color.
  static Color onAccent(Color accent) =>
      ThemeData.estimateBrightnessForColor(accent) == Brightness.dark
          ? Colors.white
          : textPrimaryLight;
}
