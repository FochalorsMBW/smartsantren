import 'dart:ui';
import 'package:flutter/material.dart';

/// SolariumBackground — The warm, ambient-light gradient background
/// shared by all Solarium-style dashboards and pages.
///
/// Usage:
/// ```dart
/// SolariumBackground(child: YourScrollView())
/// ```
class SolariumBackground extends StatelessWidget {
  final Widget child;
  final bool showOrbs;

  const SolariumBackground({
    Key? key,
    required this.child,
    this.showOrbs = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RepaintBoundary(
      child: Stack(
        children: [
          // ── Base Gradient ─────────────────────────────────────────────────
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient:
                    isDark
                        ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF1C1917),
                            Color(0xFF292524),
                            Color(0xFF1C1917),
                          ],
                        )
                        : const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFFF8FAFC), // Ice white
                            Color(0xFFFDFCFB), // Soft sand
                            Color(0xFFF0FDF4), // Mint tint
                            Color(0xFFF8FAFC),
                          ],
                          stops: [0.0, 0.4, 0.7, 1.0],
                        ),
              ),
            ),
          ),

          // ── Ambient Light Orbs ────────────────────────────────────────────
          if (showOrbs) ...[
            Positioned(
              top: -100,
              left: -60,
              child: _AmbientOrb(
                size: 300,
                color:
                    isDark
                        ? const Color(0xFF1B5E20).withValues(alpha: 0.25)
                        : const Color(0xFFFCD34D).withValues(alpha: 0.35),
              ),
            ),
            Positioned(
              bottom: -80,
              right: -80,
              child: _AmbientOrb(
                size: 260,
                color:
                    isDark
                        ? const Color(0xFF2E7D32).withValues(alpha: 0.18)
                        : const Color(0xFF6EE7B7).withValues(alpha: 0.3),
              ),
            ),
            Positioned(
              top: 200,
              right: -40,
              child: _AmbientOrb(
                size: 160,
                color:
                    isDark
                        ? Colors.white.withValues(alpha: 0.03)
                        : const Color(0xFFFBBF24).withValues(alpha: 0.2),
              ),
            ),
          ],

          // ── Content ───────────────────────────────────────────────────────
          child,
        ],
      ),
    );
  }
}

class _AmbientOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _AmbientOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0.0)],
          stops: const [0.2, 1.0],
        ),
      ),
    );
  }
}
