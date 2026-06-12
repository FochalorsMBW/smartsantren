import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:smartsantren/core/theme/app_colors.dart';

enum SolariumGlassVariant { ambient, card, panel, modal, control }

/// SolariumCard — The core building block of the Solarium design system.
/// A warm-tinted frosted glass card with iOS-style aesthetics.
class SolariumCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? tintColor;
  final double blurSigma;
  final VoidCallback? onTap;
  final Border? border;
  final List<BoxShadow>? shadows;
  final bool enableBlur;
  final bool? isLiquid;
  final bool useRepaintBoundary;
  final double? width;
  final double? height;
  final BoxConstraints? constraints;
  final SolariumGlassVariant glassVariant;

  const SolariumCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.only(bottom: 12),
    this.borderRadius = 20,
    this.tintColor,
    this.blurSigma = 12,
    this.onTap,
    this.border,
    this.shadows,
    this.enableBlur = false,
    this.isLiquid,
    this.useRepaintBoundary = false,
    this.width,
    this.height,
    this.constraints,
    this.glassVariant = SolariumGlassVariant.card,
  });

  @override
  Widget build(BuildContext context) {
    final shouldBlur = isLiquid ?? enableBlur;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Solarium warm tint — adapts gracefully to dark mode
    final defaultTint = _glassTint(isDark, shouldBlur: shouldBlur);

    final borderColor =
        glassVariant == SolariumGlassVariant.control
            ? AppColors.glassBorderSubtle(isDark)
            : AppColors.glassBorder(isDark);

    final defaultShadows =
        isDark
            ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.26),
                blurRadius: 18,
                offset: const Offset(0, 8),
                spreadRadius: -8,
              ),
            ]
            : [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 24,
                offset: const Offset(0, 8),
                spreadRadius: -2,
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ];

    // Adjust tint for performance mode (slightly more opaque if blur is disabled)
    final effectiveTint = tintColor ?? defaultTint;

    final cardContent = Container(
      width: width,
      height: height,
      constraints: constraints,
      padding: padding,
      decoration: BoxDecoration(
        color: effectiveTint,
        borderRadius: BorderRadius.circular(borderRadius),
        border: border ?? Border.all(color: borderColor, width: 1),
        boxShadow: shadows ?? defaultShadows,
      ),
      child: useRepaintBoundary ? RepaintBoundary(child: child) : child,
    );

    return Container(
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child:
            shouldBlur
                ? BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: blurSigma,
                    sigmaY: blurSigma,
                  ),
                  child: GestureDetector(onTap: onTap, child: cardContent),
                )
                : GestureDetector(onTap: onTap, child: cardContent),
      ),
    );
  }

  Color _glassTint(bool isDark, {required bool shouldBlur}) {
    switch (glassVariant) {
      case SolariumGlassVariant.ambient:
        return shouldBlur
            ? AppColors.glassAmbient(isDark)
            : AppColors.glassCard(isDark);
      case SolariumGlassVariant.card:
        return shouldBlur
            ? AppColors.glassCard(isDark)
            : AppColors.glassPanel(isDark);
      case SolariumGlassVariant.panel:
        return shouldBlur
            ? AppColors.glassPanel(isDark)
            : AppColors.glassModal(isDark);
      case SolariumGlassVariant.modal:
        return AppColors.glassModal(isDark);
      case SolariumGlassVariant.control:
        return AppColors.surfaceControl(isDark);
    }
  }
}

/// A simpler version without blur — for performance-sensitive lists.
class SolariumSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final VoidCallback? onTap;

  const SolariumSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.only(bottom: 10),
    this.borderRadius = 16,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: AppColors.surfaceCard(isDark),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: AppColors.border(isDark)),
        boxShadow:
            isDark
                ? []
                : [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: 0.06,
                    ), // Deeper shadow
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Padding(padding: padding!, child: child),
      ),
    );
  }
}
