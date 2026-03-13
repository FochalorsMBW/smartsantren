import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

class SolariumThemeReveal extends StatefulWidget {
  final Widget child;
  final ThemeMode themeMode;

  const SolariumThemeReveal({
    super.key,
    required this.child,
    required this.themeMode,
  });

  @override
  State<SolariumThemeReveal> createState() => SolariumThemeRevealState();

  static SolariumThemeRevealState? of(BuildContext context) {
    return context.findAncestorStateOfType<SolariumThemeRevealState>();
  }
}

class SolariumThemeRevealState extends State<SolariumThemeReveal>
    with SingleTickerProviderStateMixin {
  final GlobalKey _boundaryKey = GlobalKey();
  ui.Image? _oldSnapshot;
  late AnimationController _animationController;
  late Animation<double> _animation;
  Offset _revealCenter = Offset.zero;
  double _maxRadius = 0;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850), // 🧈 Slower for buttery smoothness
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOutQuart, // 🎨 Premium, weighted ease curve
    );
  }

  @override
  void dispose() {
    _oldSnapshot?.dispose();
    _animationController.dispose();
    super.dispose();
  }

  /// Buttery-Smooth 60 FPS Reveal:
  /// - Optimized path creation
  /// - Non-blocking frame synchronization
  /// - Explicit memory management
  Future<void> reveal({required Offset from}) async {
    if (_isAnimating) return;
    _isAnimating = true;

    try {
      final RenderRepaintBoundary? boundary = _boundaryKey.currentContext
          ?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        _isAnimating = false;
        return;
      }

      final size = boundary.size;
      _maxRadius = _calcMaxRadius(size, from);

      // Snapshot the current viewport
      final pixelRatio = WidgetsBinding.instance.window.devicePixelRatio;
      final image = await boundary.toImage(pixelRatio: pixelRatio);
      
      if (!mounted) {
        image.dispose();
        _isAnimating = false;
        return;
      }

      _oldSnapshot?.dispose();

      setState(() {
        _oldSnapshot = image;
        _revealCenter = from;
      });

      _animationController.reset();
      
      // Ensure the build with the new theme is scheduled before we start peeling
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        
        // Small buffer to guarantee theme paint
        await Future.delayed(const Duration(milliseconds: 16));
        
        if (mounted) {
          await _animationController.forward();
          
          if (mounted) {
            setState(() {
              _oldSnapshot?.dispose();
              _oldSnapshot = null;
              _isAnimating = false;
            });
          }
        }
      });
    } catch (e) {
      debugPrint('SolariumThemeReveal Error: $e');
      if (mounted) {
        setState(() {
          _oldSnapshot?.dispose();
          _oldSnapshot = null;
          _isAnimating = false;
        });
      }
    }
  }

  double _calcMaxRadius(Size size, Offset center) {
    final w = size.width;
    final h = size.height;
    double maxDx = (center.dx > w - center.dx) ? center.dx : w - center.dx;
    double maxDy = (center.dy > h - center.dy) ? center.dy : h - center.dy;
    return ui.Offset(maxDx, maxDy).distance;
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: _boundaryKey,
      child: Stack(
        children: [
          // New Theme (Underneath)
          widget.child,
          
          // Old Theme Snapshot (On Top, getting "punched" through)
          if (_oldSnapshot != null)
            IgnorePointer(
              child: AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  return ClipPath(
                    clipper: ButteryExplosionClipper(
                      fraction: _animation.value,
                      center: _revealCenter,
                      maxRadius: _maxRadius,
                    ),
                    child: child,
                  );
                },
                child: RawImage(
                  image: _oldSnapshot,
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height,
                  fit: BoxFit.fill,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ButteryExplosionClipper extends CustomClipper<Path> {
  final double fraction;
  final Offset center;
  final double maxRadius;

  ButteryExplosionClipper({
    required this.fraction,
    required this.center,
    required this.maxRadius,
  });

  @override
  Path getClip(Size size) {
    // 🚀 Hyper-optimized for 60FPS:
    // Using evenOdd fillType to create a "hole" without expensive CSG operations.
    final currentRadius = maxRadius * fraction;
    
    return Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addOval(Rect.fromCircle(center: center, radius: currentRadius))
      ..fillType = PathFillType.evenOdd;
  }

  @override
  bool shouldReclip(ButteryExplosionClipper oldClipper) {
    return fraction != oldClipper.fraction || center != oldClipper.center;
  }
}
