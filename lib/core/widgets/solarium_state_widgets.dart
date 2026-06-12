import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'solarium_background.dart';
import 'solarium_card.dart';
import 'solarium_empty_state.dart';

class SolariumStateScaffold extends StatelessWidget {
  final Widget child;

  const SolariumStateScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SolariumBackground(
        showOrbs: false,
        animateGradient: false,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SolariumLoadingState extends StatelessWidget {
  final String title;
  final String? subtitle;

  const SolariumLoadingState({
    super.key,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = theme.colorScheme.primary;

    return SolariumCard(
      margin: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: isDark ? 0.18 : 0.12),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.68)
                    : const Color(0xFF78716C),
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class SolariumErrorState extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SolariumErrorState({
    super.key,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return SolariumCard(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      child: SolariumEmptyState(
        icon: Icons.error_outline_rounded,
        title: title,
        subtitle: subtitle,
        actionLabel: actionLabel,
        actionIcon: Icons.refresh_rounded,
        onAction: onAction,
        iconSize: 50,
      ),
    );
  }
}

class SolariumSliverEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;

  const SolariumSliverEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SolariumEmptyState(
            icon: icon,
            title: title,
            subtitle: subtitle,
            iconSize: 48,
          ),
        ),
      ),
    );
  }
}
