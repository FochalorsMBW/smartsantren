import 'package:flutter/material.dart';

/// Solarium Design System — Spacing Scale
///
/// Consistent spacing tokens used throughout the app.
/// Based on a 4px base unit with a harmonious scale.
class AppSpacing {
  AppSpacing._();

  // ─── Scale ───────────────────────────────────────────────────────────────
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  // ─── Common Padding Patterns ─────────────────────────────────────────────

  /// Standard page horizontal padding
  static const EdgeInsets pagePaddingH =
      EdgeInsets.symmetric(horizontal: xl);

  /// Standard section padding (horizontal + top)
  static const EdgeInsets sectionPadding =
      EdgeInsets.fromLTRB(xl, xl, xl, sm);

  /// Card internal padding
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);

  /// Compact card padding
  static const EdgeInsets cardPaddingCompact = EdgeInsets.all(md);

  /// Dialog padding
  static const EdgeInsets dialogPadding = EdgeInsets.all(xxl);

  /// List item padding
  static const EdgeInsets listItemPadding =
      EdgeInsets.symmetric(horizontal: lg, vertical: md);

  /// Sidebar item padding
  static const EdgeInsets sidebarItemPadding =
      EdgeInsets.symmetric(horizontal: lg, vertical: md);

  // ─── Common SizedBox Gaps ────────────────────────────────────────────────

  /// 4px vertical gap
  static const SizedBox gapXs = SizedBox(height: xs);

  /// 8px vertical gap
  static const SizedBox gapSm = SizedBox(height: sm);

  /// 12px vertical gap
  static const SizedBox gapMd = SizedBox(height: md);

  /// 16px vertical gap
  static const SizedBox gapLg = SizedBox(height: lg);

  /// 20px vertical gap
  static const SizedBox gapXl = SizedBox(height: xl);

  /// 24px vertical gap
  static const SizedBox gapXxl = SizedBox(height: xxl);

  /// 32px vertical gap
  static const SizedBox gapXxxl = SizedBox(height: xxxl);

  /// 8px horizontal gap
  static const SizedBox hGapSm = SizedBox(width: sm);

  /// 12px horizontal gap
  static const SizedBox hGapMd = SizedBox(width: md);

  /// 16px horizontal gap
  static const SizedBox hGapLg = SizedBox(width: lg);

  /// 20px horizontal gap
  static const SizedBox hGapXl = SizedBox(width: xl);

  // ─── Layout Constants ────────────────────────────────────────────────────

  /// Sidebar width (desktop)
  static const double sidebarWidth = 260;

  /// Desktop breakpoint
  static const double desktopBreakpoint = 800;

  /// Compact desktop breakpoint
  static const double compactDesktopBreakpoint = 520;

  /// Bottom nav bar clearance for content
  static const double bottomNavClearance = 76 + 12 + 44;

  /// Check if layout is desktop based on width
  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width > desktopBreakpoint;
}
