import 'package:flutter/material.dart';

/// A premium animated version of [IndexedStack] that provides smooth transitions
/// between children while maintaining state using [IndexedStack] internally.
class SolariumAnimatedIndexedStack extends StatefulWidget {
  final int index;
  final List<Widget> children;
  final Duration duration;
  final Curve curve;

  const SolariumAnimatedIndexedStack({
    super.key,
    required this.index,
    required this.children,
    this.duration = const Duration(milliseconds: 500),
    this.curve = Curves.easeInOutCubicEmphasized,
  });

  @override
  State<SolariumAnimatedIndexedStack> createState() =>
      _SolariumAnimatedIndexedStackState();
}

class _SolariumAnimatedIndexedStackState
    extends State<SolariumAnimatedIndexedStack>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  int _prevIndex = 0;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.index;
    _prevIndex = widget.index;
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = CurvedAnimation(parent: _controller, curve: widget.curve);
    _controller.value = 1.0; // Start fully visible
  }

  @override
  void didUpdateWidget(SolariumAnimatedIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _prevIndex = _currentIndex;
            _currentIndex = widget.index;
            _controller.forward(from: 0.0);
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool goingRight = _currentIndex > _prevIndex;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Stack(
          children: List.generate(widget.children.length, (i) {
            final bool isActive = i == _currentIndex;
            final bool isPrev = i == _prevIndex;

            if (!isActive && !isPrev) {
              return const SizedBox.shrink();
            }

            // Transition logic
            double opacity = 1.0;
            Offset offset = Offset.zero;

            if (isActive) {
              opacity = _animation.value;
              // Subtle slide in
              final slideDist = goingRight ? 0.15 : -0.15;
              offset = Offset(slideDist * (1.0 - _animation.value), 0);
            } else if (isPrev) {
              opacity = 1.0 - _animation.value;
              // Subtle slide out
              final slideDist = goingRight ? -0.15 : 0.15;
              offset = Offset(slideDist * _animation.value, 0);
            }

            return IgnorePointer(
              ignoring: !isActive,
              child: Opacity(
                opacity: opacity.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(
                    offset.dx * MediaQuery.of(context).size.width,
                    0,
                  ),
                  child:
                      i == _currentIndex || i == _prevIndex
                          ? widget.children[i]
                          : const SizedBox.shrink(),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
