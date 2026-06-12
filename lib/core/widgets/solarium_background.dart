import 'package:flutter/material.dart';

/// SolariumBackground — The warm, ambient-light gradient background
/// shared by all Solarium-style dashboards and pages.
///
/// V2 — Enhanced with: animated gradient shimmer, parallax-aware orbs,
/// and optional scroll offset for orb movement.
class SolariumBackground extends StatefulWidget {
  final Widget child;
  final bool showOrbs;
  /// Set to false by default for performance on low-spec devices.
  final bool animateGradient;
  final ScrollController? scrollController;

  const SolariumBackground({
    super.key,
    required this.child,
    this.showOrbs = true,
    this.animateGradient = false,
    this.scrollController,
  });

  @override
  State<SolariumBackground> createState() => _SolariumBackgroundState();
}

class _SolariumBackgroundState extends State<SolariumBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;
  double _scrollOffset = 0;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );

    if (widget.animateGradient) {
      _shimmerController.repeat(reverse: true);
    }

    widget.scrollController?.addListener(_handleScroll);
  }

  void _handleScroll() {
    if (widget.scrollController != null && mounted) {
      setState(() {
        _scrollOffset = widget.scrollController!.offset;
      });
    }
  }

  @override
  void didUpdateWidget(SolariumBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController?.removeListener(_handleScroll);
      widget.scrollController?.addListener(_handleScroll);
    }
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    widget.scrollController?.removeListener(_handleScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RepaintBoundary(
      child: Stack(
        children: [
          // ── Animated Base Gradient ─────────────────────────────────────
          Positioned.fill(
            child:
                widget.animateGradient
                    ? AnimatedBuilder(
                      animation: _shimmerController,
                      builder: (context, _) {
                        final t = _shimmerController.value;
                        return Container(
                          decoration: BoxDecoration(
                            gradient:
                                isDark
                                    ? LinearGradient(
                                      begin: Alignment(
                                        -1.0 + t * 0.3,
                                        -1.0 + t * 0.2,
                                      ),
                                      end: Alignment(
                                        1.0 - t * 0.2,
                                        1.0 - t * 0.3,
                                      ),
                                      colors: const [
                                        Color(0xFF1C1917),
                                        Color(0xFF252220),
                                        Color(0xFF1E1B18),
                                        Color(0xFF1C1917),
                                      ],
                                      stops: [
                                        0.0,
                                        0.3 + t * 0.1,
                                        0.7 - t * 0.1,
                                        1.0,
                                      ],
                                    )
                                    : LinearGradient(
                                      begin: Alignment(
                                        -1.0 + t * 0.4,
                                        -1.0 + t * 0.3,
                                      ),
                                      end: Alignment(
                                        1.0 - t * 0.3,
                                        1.0 - t * 0.4,
                                      ),
                                      colors: const [
                                        Color(0xFFF8FAFC), // Ice white
                                        Color(0xFFFEFCFA), // Warm sand
                                        Color(0xFFF0FDF4), // Mint tint
                                        Color(0xFFFFF8E7), // Cream
                                        Color(0xFFF8FAFC),
                                      ],
                                      stops: [
                                        0.0,
                                        0.25 + t * 0.05,
                                        0.5,
                                        0.75 - t * 0.05,
                                        1.0,
                                      ],
                                    ),
                          ),
                        );
                      },
                    )
                    : Container(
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
                                    Color(0xFFF8FAFC),
                                    Color(0xFFFDFCFB),
                                    Color(0xFFF0FDF4),
                                    Color(0xFFF8FAFC),
                                  ],
                                  stops: [0.0, 0.4, 0.7, 1.0],
                                ),
                      ),
                    ),
          ),

          // ── Ambient Light Orbs (Parallax) ─────────────────────────────
          if (widget.showOrbs) ...[
            Positioned(
              top: -100 - (_scrollOffset * 0.15),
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
              bottom: -80 + (_scrollOffset * 0.08),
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
              top: 200 - (_scrollOffset * 0.12),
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

          // ── Content ─────────────────────────────────────────────────────
          widget.child,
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
