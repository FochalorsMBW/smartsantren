import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/widgets/smartsantren_logo.dart';
import 'dart:async';

/// SolariumSplashScreen — A premium animated splash screen
/// with brand logo reveal and supporting text animation.
class SolariumSplashScreen extends StatefulWidget {
  final VoidCallback? onFinished;

  const SolariumSplashScreen({super.key, this.onFinished});

  @override
  State<SolariumSplashScreen> createState() => _SolariumSplashScreenState();
}

class _SolariumSplashScreenState extends State<SolariumSplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _textController;
  late AnimationController _pulseController;

  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _logoRotation;
  late Animation<double> _subtitleOpacity;
  late Animation<double> _pulseAnimation;
  late Animation<double> _shimmerAnimation;
  final List<Timer> _sequenceTimers = [];

  @override
  void initState() {
    super.initState();

    // Logo entrance
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _logoScale = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.7, curve: Curves.elasticOut),
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
      ),
    );

    _logoRotation = Tween<double>(begin: -0.1, end: 0.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutCubic),
      ),
    );

    // Text entrance (staggered)
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _subtitleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _textController,
        curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
      ),
    );

    _shimmerAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _textController,
        curve: const Interval(0.6, 1.0, curve: Curves.easeInOut),
      ),
    );

    // Ambient pulse
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Sequence the animations
    _startAnimationSequence();
  }

  void _startAnimationSequence() {
    _scheduleSequence(const Duration(milliseconds: 300), () {
      _logoController.forward();
    });
    _scheduleSequence(const Duration(milliseconds: 900), () {
      _textController.forward();
    });
    _scheduleSequence(const Duration(milliseconds: 2700), () {
      widget.onFinished?.call();
    });
  }

  void _scheduleSequence(Duration delay, VoidCallback action) {
    final timer = Timer(delay, () {
      if (!mounted) return;
      action();
    });
    _sequenceTimers.add(timer);
  }

  @override
  void dispose() {
    for (final timer in _sequenceTimers) {
      timer.cancel();
    }
    _logoController.dispose();
    _textController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final deepGreen = const Color(0xFF1B5E20);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors:
                isDark
                    ? [const Color(0xFF1C1917), const Color(0xFF292524)]
                    : [const Color(0xFFF8FAFC), const Color(0xFFF0FDF4)],
          ),
        ),
        child: Stack(
          children: [
            // Ambient orbs
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Stack(
                  children: [
                    Positioned(
                      top: -100,
                      left: -60,
                      child: Transform.scale(
                        scale: _pulseAnimation.value,
                        child: Container(
                          width: 300,
                          height: 300,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                (isDark ? deepGreen : const Color(0xFFFCD34D))
                                    .withValues(alpha: 0.3),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -80,
                      right: -80,
                      child: Transform.scale(
                        scale: 2.0 - _pulseAnimation.value,
                        child: Container(
                          width: 260,
                          height: 260,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                (isDark
                                        ? const Color(0xFF2E7D32)
                                        : const Color(0xFF6EE7B7))
                                    .withValues(alpha: 0.25),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),

            // Main content
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo
                  AnimatedBuilder(
                    animation: _logoController,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _logoOpacity.value,
                        child: Transform.scale(
                          scale: _logoScale.value,
                          child: Transform.rotate(
                            angle: _logoRotation.value,
                            child: child,
                          ),
                        ),
                      );
                    },
                    child: const SmartSantrenLogo(
                      showWordmark: true,
                      width: 190,
                      height: 190,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Subtitle
                  AnimatedBuilder(
                    animation: _subtitleOpacity,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _subtitleOpacity.value,
                        child: child,
                      );
                    },
                    child: Text(
                      'Portal Akademik Pesantren Modern',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color:
                            isDark
                                ? Colors.grey.shade400
                                : const Color(0xFF78716C),
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),

                  const SizedBox(height: 48),

                  // Loading indicator
                  AnimatedBuilder(
                    animation: _shimmerAnimation,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _shimmerAnimation.value,
                        child: child,
                      );
                    },
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isDark ? Colors.greenAccent : deepGreen,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
