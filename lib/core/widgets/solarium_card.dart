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
  final bool? isLiquid;
  final bool useRepaintBoundary;
  final double? width;
  final double? height;
  final BoxConstraints? constraints;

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
    this.isLiquid,
    this.useRepaintBoundary = false,
    this.width,
    this.height,
    this.constraints,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final shouldBlur = isLiquid ?? enableBlur;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Solarium warm tint — adapts gracefully to dark mode
    final defaultTint =
        isDark
            ? Colors.white.withValues(alpha: 0.07)
            : Colors.white.withValues(alpha: 0.75); // Slightly more solid in light mode

    final borderColor =
        isDark
            ? Colors.white.withValues(alpha: 0.12)
            : Colors.black.withValues(alpha: 0.06); // Darker tint for definition

    final defaultShadows =
        isDark
            ? <BoxShadow>[]
            : [
              // Premium multi-layer shadow for depth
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
    final effectiveTint =
        tintColor ??
        (shouldBlur
            ? defaultTint
            : (isDark
                ? const Color(0xFF1A1A1A).withValues(alpha: 0.75)
                : Colors.white.withValues(alpha: 0.92)));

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
                  : Colors.black.withValues(alpha: 0.08), // Stronger border
        ),
        boxShadow:
            isDark
                ? []
                : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06), // Deeper shadow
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
