import 'dart:async';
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
  bool _isExplosion = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: 1000,
      ), // Slightly longer for more dramatic feel
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOutQuart,
    );
  }

  @override
  void dispose() {
    _oldSnapshot?.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> reveal({required Offset from}) async {
    if (_isAnimating) return;
    _isAnimating = true;

    final completer = Completer<void>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      completer.complete();
    });
    await completer.future;

    if (!mounted) {
      _isAnimating = false;
      return;
    }

    try {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      // If we are currently DARK, we are going to LIGHT -> Explosion (hole expands)
      // If we are currently LIGHT, we are going to DARK -> Implosion (light shrinks)
      _isExplosion = isDark;

      final RenderRepaintBoundary? boundary =
          _boundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null || !boundary.hasSize || boundary.debugNeedsLayout) {
        _isAnimating = false;
        return;
      }

      final size = boundary.size;
      _maxRadius = _calcMaxRadius(size, from);

      final pixelRatio = MediaQuery.of(context).devicePixelRatio;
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

      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;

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
          widget.child,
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
                      isExplosion: _isExplosion,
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
  final bool isExplosion;

  ButteryExplosionClipper({
    required this.fraction,
    required this.center,
    required this.maxRadius,
    required this.isExplosion,
  });

  @override
  Path getClip(Size size) {
    final path = Path();

    if (isExplosion) {
      // Dark -> Light: Hole expands
      final currentRadius = maxRadius * fraction;
      path.addRect(Rect.fromLTWH(0, 0, size.width, size.height));
      path.addOval(Rect.fromCircle(center: center, radius: currentRadius));
      path.fillType = PathFillType.evenOdd;
    } else {
      // Light -> Dark: Visible light circle shrinks
      final currentRadius = maxRadius * (1.0 - fraction);
      path.addOval(Rect.fromCircle(center: center, radius: currentRadius));
    }

    return path;
  }

  @override
  bool shouldReclip(ButteryExplosionClipper oldClipper) {
    return fraction != oldClipper.fraction ||
        center != oldClipper.center ||
        isExplosion != oldClipper.isExplosion;
  }
}
