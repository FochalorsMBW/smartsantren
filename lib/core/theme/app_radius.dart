import 'package:flutter/material.dart';

/// Solarium Design System — Border Radius Tokens
///
/// Consistent border radius values used across the app.
/// Replaces hardcoded `BorderRadius.circular(X)` calls.
class AppRadius {
  AppRadius._();

  // ─── Scale ───────────────────────────────────────────────────────────────
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 28;
  static const double pill = 100;

  // ─── Pre-built BorderRadius ──────────────────────────────────────────────

  /// 8px — small chips, tags
  static final BorderRadius radiusXs = BorderRadius.circular(xs);

  /// 12px — compact items, sidebar items, small buttons
  static final BorderRadius radiusSm = BorderRadius.circular(sm);

  /// 14px — input fields, standard buttons
  static final BorderRadius radiusMd = BorderRadius.circular(md);

  /// 20px — cards, surfaces (primary card radius)
  static final BorderRadius radiusLg = BorderRadius.circular(lg);

  /// 24px — dialogs, sheets, quick fill pills
  static final BorderRadius radiusXl = BorderRadius.circular(xl);

  /// 28px — login card, major glass containers
  static final BorderRadius radiusXxl = BorderRadius.circular(xxl);

  /// Full pill shape — badges, navigation pills
  static final BorderRadius radiusPill = BorderRadius.circular(pill);

  // ─── Common ShapeBorder ──────────────────────────────────────────────────

  /// Card shape (20px)
  static final ShapeBorder cardShape = RoundedRectangleBorder(
    borderRadius: radiusLg,
  );

  /// Button shape (14px)
  static final ShapeBorder buttonShape = RoundedRectangleBorder(
    borderRadius: radiusMd,
  );

  /// Dialog shape (24px)
  static final ShapeBorder dialogShape = RoundedRectangleBorder(
    borderRadius: radiusXl,
  );

  /// Bottom sheet shape (24px top)
  static const ShapeBorder bottomSheetShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  );
}
