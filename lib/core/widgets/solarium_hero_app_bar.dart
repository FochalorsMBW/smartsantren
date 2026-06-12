import 'package:flutter/material.dart';
import 'package:smartsantren/core/theme/app_colors.dart';
import 'package:smartsantren/core/theme/app_radius.dart';
import 'package:smartsantren/core/theme/app_typography.dart';

/// Solarium Design System — Unified Hero App Bar
///
/// A SliverAppBar with gradient background, greeting, and stats badges.
/// Used consistently across Admin, Mentor, and Santri dashboards.
class SolariumHeroAppBar extends StatelessWidget {
  final String greeting;
  final String name;
  final bool isDark;
  final bool isDesktop;
  final Color accentColor;
  final double expandedHeight;
  final List<SolariumHeroBadge> badges;
  final List<Widget>? actions;
  final Widget? desktopContent;

  const SolariumHeroAppBar({
    super.key,
    this.greeting = "Assalamu'alaikum,",
    required this.name,
    required this.isDark,
    required this.isDesktop,
    required this.accentColor,
    this.expandedHeight = 200,
    this.badges = const [],
    this.actions,
    this.desktopContent,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      expandedHeight: isDesktop ? 130 : expandedHeight,
      backgroundColor: isDark
          ? AppColors.charcoal
          : const Color(0xFFF8FAFC),
      foregroundColor: isDark ? Colors.white : Colors.black87,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: !isDesktop,
      leadingWidth: isDesktop ? 0 : 56,
      actions: actions,
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.pin,
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [AppColors.charcoal, AppColors.stoneDark]
                  : [
                      const Color(0xFFF0FDF4),
                      const Color(0xFFECFDF5),
                    ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: isDesktop
                  ? (desktopContent ?? _buildDesktopHero(context))
                  : _buildMobileHero(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileHero() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          greeting,
          style: AppTypography.salam(isDark: isDark),
        ),
        const SizedBox(height: 2),
        Text(
          name,
          style: AppTypography.displayLarge(isDark: isDark),
        ),
        const SizedBox(height: 12),
        if (badges.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: badges,
          ),
      ],
    );
  }

  Widget _buildDesktopHero(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                greeting,
                style: AppTypography.salam(isDark: isDark),
              ),
              const SizedBox(height: 2),
              Text(
                name,
                style: AppTypography.displayLarge(isDark: isDark),
              ),
            ],
          ),
        ),
        if (badges.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: badges,
          ),
      ],
    );
  }
}

/// A small status badge displayed in the hero area.
class SolariumHeroBadge extends StatelessWidget {
  final String value;
  final String label;
  final Color accentColor;
  final bool isDark;

  const SolariumHeroBadge({
    super.key,
    required this.value,
    required this.label,
    required this.accentColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.08)
            : accentColor.withValues(alpha: 0.1),
        borderRadius: AppRadius.radiusPill,
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : accentColor.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: AppTypography.labelSmall(
              color: accentColor,
            ).copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.labelSmall(isDark: isDark).copyWith(
              color: isDark ? Colors.white54 : Colors.black45,
            ),
          ),
        ],
      ),
    );
  }
}
