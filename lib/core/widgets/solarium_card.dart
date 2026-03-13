import 'dart:ui';
import 'package:flutter/material.dart';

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
  final bool useRepaintBoundary;
  final double? width;
  final double? height;

  const SolariumCard({
    Key? key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.only(bottom: 12),
    this.borderRadius = 20,
    this.tintColor,
    this.blurSigma = 12,
    this.onTap,
    this.border,
    this.shadows,
    this.enableBlur = true,
    this.useRepaintBoundary = false,
    this.width,
    this.height,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Solarium warm tint — adapts gracefully to dark mode
    final defaultTint =
        isDark
            ? Colors.white.withValues(alpha: 0.07)
            : Colors.white.withValues(alpha: 0.65);

    final borderColor =
        isDark
            ? Colors.white.withValues(alpha: 0.12)
            : Colors.white.withValues(alpha: 0.6);

    final defaultShadows =
        isDark
            ? <BoxShadow>[]
            : [
              BoxShadow(
                color: isDark
                    ? Colors.transparent
                    : Colors.black.withValues(alpha: 0.03),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ];

    // Adjust tint for performance mode (slightly more opaque if blur is disabled)
    final effectiveTint =
        tintColor ??
        (enableBlur
            ? defaultTint
            : (isDark
                ? const Color(0xFF1A1A1A).withValues(alpha: 0.75)
                : Colors.white.withValues(alpha: 0.9)));

    final cardContent = Container(
      width: width,
      height: height,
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
            enableBlur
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
}

/// A simpler version without blur — for performance-sensitive lists.
class SolariumSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final VoidCallback? onTap;

  const SolariumSurface({
    Key? key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.only(bottom: 10),
    this.borderRadius = 16,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color:
              isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.05),
        ),
        boxShadow:
            isDark
                ? []
                : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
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
