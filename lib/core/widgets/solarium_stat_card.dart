import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'solarium_card.dart';

/// SolariumStatCard — Unified stat card with animated counter,
/// trend indicator, and 3 size variants: compact, standard, hero.
enum StatCardVariant { compact, standard, hero }

class SolariumStatCard extends StatefulWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final StatCardVariant variant;
  final double? trendPercent; // +2.5 or -1.3
  final VoidCallback? onTap;
  final bool animateValue;

  const SolariumStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.variant = StatCardVariant.standard,
    this.trendPercent,
    this.onTap,
    this.animateValue = true,
  });

  @override
  State<SolariumStatCard> createState() => _SolariumStatCardState();
}

class _SolariumStatCardState extends State<SolariumStatCard>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _pressController;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;
  late Animation<double> _counterAnim;
  late Animation<double> _pressScaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _scaleAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
      ),
    );

    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
      ),
    );

    _counterAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _controller.forward();

    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      reverseDuration: const Duration(milliseconds: 200),
      value: 0.0,
    );
    _pressScaleAnim = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _pressController.dispose();
    super.dispose();
  }

  String _animatedValue(double progress) {
    if (!widget.animateValue) return widget.value;

    // Try to parse as number for count-up effect
    final numValue = int.tryParse(widget.value);
    if (numValue != null) {
      return (numValue * progress).round().toString();
    }

    // For percentage values like "85%"
    final percentMatch = RegExp(r'^(\d+)%$').firstMatch(widget.value);
    if (percentMatch != null) {
      final num = int.parse(percentMatch.group(1)!);
      return '${(num * progress).round()}%';
    }

    return widget.value;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FadeTransition(
      opacity: _fadeAnim,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: GestureDetector(
          onTapDown:
              widget.onTap != null ? (_) => _pressController.forward() : null,
          onTapUp:
              widget.onTap != null
                  ? (_) {
                    _pressController.reverse();
                    widget.onTap?.call();
                  }
                  : null,
          onTapCancel:
              widget.onTap != null ? () => _pressController.reverse() : null,
          child: ScaleTransition(
            scale: _pressScaleAnim,
            child: _buildVariant(isDark),
          ),
        ),
      ),
    );
  }

  Widget _buildVariant(bool isDark) {
    switch (widget.variant) {
      case StatCardVariant.compact:
        return _buildCompact(isDark);
      case StatCardVariant.standard:
        return _buildStandard(isDark);
      case StatCardVariant.hero:
        return _buildHero(isDark);
    }
  }

  Widget _buildCompact(bool isDark) {
    return SolariumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(14),
      enableBlur: false,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: widget.color.withValues(alpha: isDark ? 0.2 : 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(widget.icon, size: 18, color: widget.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white54 : Colors.black45,
                  ),
                ),
                const SizedBox(height: 2),
                AnimatedBuilder(
                  animation: _counterAnim,
                  builder: (context, _) {
                    return Text(
                      _animatedValue(_counterAnim.value),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : const Color(0xFF1C1917),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          if (widget.trendPercent != null) _buildTrend(isDark),
        ],
      ),
    );
  }

  Widget _buildStandard(bool isDark) {
    return SolariumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(18),
      enableBlur: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: isDark ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(widget.icon, size: 20, color: widget.color),
              ),
              if (widget.trendPercent != null) _buildTrend(isDark),
            ],
          ),
          const SizedBox(height: 14),
          AnimatedBuilder(
            animation: _counterAnim,
            builder: (context, _) {
              return Text(
                _animatedValue(_counterAnim.value),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF1C1917),
                  letterSpacing: -0.5,
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          Text(
            widget.label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white54 : Colors.black45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(bool isDark) {
    return SolariumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(24),
      enableBlur: true,
      tintColor: widget.color.withValues(alpha: isDark ? 0.15 : 0.08),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: isDark ? 0.25 : 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(widget.icon, size: 28, color: widget.color),
              ),
              const Spacer(),
              if (widget.trendPercent != null) _buildTrend(isDark),
            ],
          ),
          const SizedBox(height: 20),
          AnimatedBuilder(
            animation: _counterAnim,
            builder: (context, _) {
              return Text(
                _animatedValue(_counterAnim.value),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF1C1917),
                  letterSpacing: -1.0,
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          Text(
            widget.label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white60 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrend(bool isDark) {
    final isPositive = widget.trendPercent! >= 0;
    final trendColor = isPositive ? Colors.green : Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: trendColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPositive
                ? Icons.trending_up_rounded
                : Icons.trending_down_rounded,
            size: 14,
            color: trendColor,
          ),
          const SizedBox(width: 4),
          Text(
            '${isPositive ? '+' : ''}${widget.trendPercent!.toStringAsFixed(1)}%',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: trendColor,
            ),
          ),
        ],
      ),
    );
  }
}
