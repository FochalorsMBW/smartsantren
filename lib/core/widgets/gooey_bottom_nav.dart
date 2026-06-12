import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/theme/app_colors.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Data model for each tab item
// ─────────────────────────────────────────────────────────────────────────────

class GooeySubMenuItem {
  final IconData icon;
  final String label;
  const GooeySubMenuItem({required this.icon, required this.label});
}

class GooeyNavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final List<GooeySubMenuItem>? subMenu;

  const GooeyNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.subMenu,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Main Gooey Bottom Navigation Widget
// ─────────────────────────────────────────────────────────────────────────────

class GooeyBottomNav extends StatefulWidget {
  final List<GooeyNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onIndexChanged;
  final Function(int, String)? onSubMenuSelected; // New callback
  final Color accentColor;
  final bool isDark;
  final double itemHeight;

  const GooeyBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onIndexChanged,
    this.onSubMenuSelected, // New
    required this.accentColor,
    this.isDark = false,
    this.itemHeight = 64,
  });

  @override
  State<GooeyBottomNav> createState() => _GooeyBottomNavState();
}

class _GooeyBottomNavState extends State<GooeyBottomNav>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  int _fromIndex = 0;
  int _toIndex = 0;

  @override
  void initState() {
    super.initState();
    _fromIndex = widget.currentIndex;
    _toIndex = widget.currentIndex;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..value = 1.0;

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void didUpdateWidget(GooeyBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _fromIndex = oldWidget.currentIndex;
      _toIndex = widget.currentIndex;
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottomPad),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: widget.itemHeight,
            decoration: BoxDecoration(
              color: AppColors.glassAmbient(widget.isDark),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: AppColors.glassBorderSubtle(widget.isDark),
                width: 0.8,
              ),
            ),
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, _) {
                return CustomPaint(
                  painter: _GooeyBlobPainter(
                    itemCount: widget.items.length,
                    fromIndex: _fromIndex,
                    toIndex: _toIndex,
                    progress: _animation.value,
                    accentColor: widget.accentColor,
                    isDark: widget.isDark,
                  ),
                  child: Row(
                    children: List.generate(widget.items.length, (i) {
                      final item = widget.items[i];
                      return Expanded(
                        child: _GooeyNavItem(
                          item: item,
                          isSelected: widget.currentIndex == i,
                          accentColor: widget.accentColor,
                          isDark: widget.isDark,
                          onTap: (globalOffset) {
                            if (i != widget.currentIndex) {
                              widget.onIndexChanged(i);
                            } else if (item.subMenu != null) {
                              _showSubMenu(context, i, item, globalOffset);
                            }
                          },
                        ),
                      );
                    }),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _showSubMenu(
    BuildContext context,
    int index,
    GooeyNavItem item,
    Offset offset,
  ) {
    // Show custom floating branch overlay
    _showFloatingBranch(context, index, item, offset);
  }

  void _showFloatingBranch(
    BuildContext context,
    int index,
    GooeyNavItem item,
    Offset offset,
  ) {
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder:
          (context) => _FloatingBranchOverlay(
            offset: offset,
            item: item,
            accentColor: widget.accentColor,
            isDark: widget.isDark,
            onSelected: (value) {
              entry.remove();
              if (widget.onSubMenuSelected != null) {
                widget.onSubMenuSelected!(index, value);
              }
            },
            onDismiss: () => entry.remove(),
          ),
    );

    Overlay.of(context).insert(entry);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Floating Branch Overlay — Custom iconic vertical branch
// ─────────────────────────────────────────────────────────────────────────────

class _FloatingBranchOverlay extends StatefulWidget {
  final Offset offset;
  final GooeyNavItem item;
  final Color accentColor;
  final bool isDark;
  final Function(String) onSelected;
  final VoidCallback onDismiss;

  const _FloatingBranchOverlay({
    required this.offset,
    required this.item,
    required this.accentColor,
    required this.isDark,
    required this.onSelected,
    required this.onDismiss,
  });

  @override
  State<_FloatingBranchOverlay> createState() => _FloatingBranchOverlayState();
}

class _FloatingBranchOverlayState extends State<_FloatingBranchOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subMenu = widget.item.subMenu!;

    return GestureDetector(
      onTap: widget.onDismiss,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        children: [
          Positioned(
            // Centering the expanded pill relative to the icon
            left: widget.offset.dx - 80,
            bottom: MediaQuery.of(context).size.height - widget.offset.dy + 12,
            child: ScaleTransition(
              scale: _animation,
              alignment: Alignment.bottomCenter,
              child: FadeTransition(
                opacity: _animation,
                child: Material(
                  color: Colors.transparent,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 160, // Wider pill for labels
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.glassAmbient(widget.isDark),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                          border: Border.all(
                            color: widget.accentColor.withValues(alpha: 0.25),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(subMenu.length, (index) {
                            final subItem = subMenu[index];
                            // Staggered animation for each item
                            final itemAnimation = CurvedAnimation(
                              parent: _controller,
                              curve: Interval(
                                (index / subMenu.length) * 0.4,
                                1.0,
                                curve: Curves.easeOutBack,
                              ),
                            );

                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (index > 0)
                                  Container(
                                    width: 1,
                                    height: 10,
                                    margin: const EdgeInsets.symmetric(
                                      vertical: 2,
                                    ),
                                    color: widget.accentColor.withValues(
                                      alpha: 0.2,
                                    ),
                                  ),
                                InkWell(
                                  onTap: () => widget.onSelected(subItem.label),
                                  borderRadius: BorderRadius.circular(16),
                                  child: AnimatedBuilder(
                                    animation: itemAnimation,
                                    builder: (context, child) {
                                      final opacity = itemAnimation.value.clamp(
                                        0.0,
                                        1.0,
                                      );
                                      return Transform.translate(
                                        offset: Offset(
                                          0,
                                          (1 - itemAnimation.value) * 10,
                                        ),
                                        child: Opacity(
                                          opacity: opacity,
                                          child: child,
                                        ),
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            subItem.icon,
                                            color: widget.accentColor,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              subItem.label,
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                    color:
                                                        widget.isDark
                                                            ? Colors.white
                                                            : Colors.black87,
                                                  ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                      // Elegant connector line
                      Container(
                        width: 2,
                        height: 20,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              widget.accentColor.withValues(alpha: 0.4),
                              widget.accentColor.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Gooey Blob Painter — the magic happens here
// ─────────────────────────────────────────────────────────────────────────────

class _GooeyBlobPainter extends CustomPainter {
  final int itemCount;
  final int fromIndex;
  final int toIndex;
  final double progress; // 0.0–1.0 animated
  final Color accentColor;
  final bool isDark;

  const _GooeyBlobPainter({
    required this.itemCount,
    required this.fromIndex,
    required this.toIndex,
    required this.progress,
    required this.accentColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final itemWidth = size.width / itemCount;
    final centerY = size.height * 0.44;

    // At rest: wide oval tablet shape
    const pillHalfW = 28.0; // half-width  → full pill = 56dp wide
    const pillHalfH = 16.0; // half-height → full pill = 32dp tall
    const pillCorner = pillHalfH;
    const glowExtra = 6.0;

    final fromX = itemWidth * fromIndex + itemWidth / 2;
    final toX = itemWidth * toIndex + itemWidth / 2;
    final goingRight = toIndex >= fromIndex;

    // Separate easing for head vs tail creates the stretch/gooey feel
    final headProgress =
        goingRight
            ? Curves.easeOut.transform(progress)
            : Curves.easeIn.transform(progress);
    final tailProgress =
        goingRight
            ? Curves.easeIn.transform(progress)
            : Curves.easeOut.transform(progress);

    final headX = lerpDouble(fromX, toX, headProgress)!;
    final tailX = lerpDouble(fromX, toX, tailProgress)!;

    final leftX = math.min(headX, tailX);
    final rightX = math.max(headX, tailX);
    final stretch = rightX - leftX;

    final blobCenterX = lerpDouble(fromX, toX, progress)!;

    // Calculate pill boundaries
    final pLeft =
        (stretch > pillHalfW * 0.25)
            ? leftX - pillHalfW
            : blobCenterX - pillHalfW;
    final pRight =
        (stretch > pillHalfW * 0.25)
            ? rightX + pillHalfW
            : blobCenterX + pillHalfW;

    final top = centerY - pillHalfH;
    final bottom = centerY + pillHalfH;

    // ── Paints ───────────────────────────────────────────────────────────────
    final blobPaint =
        Paint()
          ..color = accentColor.withValues(alpha: isDark ? 0.30 : 0.18)
          ..style = PaintingStyle.fill;

    final glowPaint =
        Paint()
          ..color = accentColor.withValues(alpha: isDark ? 0.14 : 0.09)
          ..style = PaintingStyle.fill
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final highlightPaint =
        Paint()
          ..color = accentColor.withValues(alpha: isDark ? 0.55 : 0.50)
          ..style = PaintingStyle.fill;

    // ── Draw Glow ────────────────────────────────────────────────────────────
    canvas.drawRRect(
      RRect.fromLTRBR(
        pLeft - glowExtra,
        top - glowExtra * 0.5,
        pRight + glowExtra,
        bottom + glowExtra * 0.5,
        Radius.circular(pillCorner + glowExtra),
      ),
      glowPaint,
    );

    // ── Draw main oval pill ──────────────────────────────────────────────────
    canvas.drawRRect(
      RRect.fromLTRBR(
        pLeft,
        top,
        pRight,
        bottom,
        const Radius.circular(pillCorner),
      ),
      blobPaint,
    );

    // ── Tiny inner highlight dot ─────────────────────────────────────────────
    canvas.drawCircle(
      Offset(blobCenterX - pillHalfW * 0.45, centerY - pillHalfH * 0.35),
      pillHalfH * 0.18,
      highlightPaint,
    );
  }

  @override
  bool shouldRepaint(_GooeyBlobPainter old) =>
      old.progress != progress ||
      old.fromIndex != fromIndex ||
      old.toIndex != toIndex ||
      old.accentColor != accentColor;
}

// ─────────────────────────────────────────────────────────────────────────────
// Individual nav item widget
// ─────────────────────────────────────────────────────────────────────────────

class _GooeyNavItem extends StatelessWidget {
  final GooeyNavItem item;
  final bool isSelected;
  final Color accentColor;
  final bool isDark;
  final Function(Offset) onTap;

  const _GooeyNavItem({
    required this.item,
    required this.isSelected,
    required this.accentColor,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final unselectedColor =
        isDark
            ? Colors.white.withValues(alpha: 0.35)
            : Colors.black.withValues(alpha: 0.30);

    return GestureDetector(
      onTapDown: (details) => onTap(details.globalPosition),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ── Animated icon swap ───────────────────────────────────────────
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutBack,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder:
                      (child, anim) => ScaleTransition(
                        scale: Tween<double>(
                          begin: 0.6,
                          end: 1.0,
                        ).animate(anim),
                        child: FadeTransition(opacity: anim, child: child),
                      ),
                  child: Icon(
                    isSelected ? item.selectedIcon : item.icon,
                    key: ValueKey(isSelected),
                    color: isSelected ? accentColor : unselectedColor,
                    size: isSelected ? 22 : 19,
                  ),
                ),
                if (item.subMenu != null)
                  Positioned(
                    top: -4,
                    right: -6,
                    child: Icon(
                      Icons.keyboard_arrow_up_rounded,
                      size: 10,
                      color: isSelected ? accentColor : unselectedColor,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            // ── Animated label ───────────────────────────────────────────────
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: GoogleFonts.plusJakartaSans(
                fontSize: isSelected ? 9.5 : 8.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                color: isSelected ? accentColor : unselectedColor,
                letterSpacing: isSelected ? 0.1 : 0,
              ),
              child: Text(item.label),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Slide Page Transition helper — use with AnimatedSwitcher
// ─────────────────────────────────────────────────────────────────────────────

/// Wraps [child] in a slide transition for use with [AnimatedSwitcher].
/// [goingRight] determines slide direction (from right if true, from left if false).
class GooeyPageTransition extends StatelessWidget {
  final Widget child;
  final Animation<double> animation;
  final bool goingRight;

  const GooeyPageTransition({
    super.key,
    required this.child,
    required this.animation,
    required this.goingRight,
  });

  @override
  Widget build(BuildContext context) {
    final offsetTween = Tween<Offset>(
      begin: goingRight ? const Offset(1.0, 0) : const Offset(-1.0, 0),
      end: Offset.zero,
    );
    return SlideTransition(
      position: offsetTween.animate(
        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
      ),
      child: FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      ),
    );
  }
}
