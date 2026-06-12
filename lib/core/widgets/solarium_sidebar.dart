import 'package:flutter/material.dart';
import 'package:smartsantren/core/theme/app_colors.dart';
import 'package:smartsantren/core/theme/app_radius.dart';
import 'package:smartsantren/core/theme/app_spacing.dart';
import 'package:smartsantren/core/theme/app_typography.dart';
import 'package:smartsantren/core/widgets/smartsantren_logo.dart';

/// Solarium Design System — Unified Sidebar Widget
///
/// Used by all roles (Admin, Mentor, Santri) for desktop navigation.
/// Provides consistent styling, animations, and layout patterns.
class SolariumSidebar extends StatelessWidget {
  final bool isDark;
  final Color accentColor;
  final List<SolariumSidebarSection> sections;
  final Widget? footer;

  const SolariumSidebar({
    super.key,
    required this.isDark,
    required this.accentColor,
    required this.sections,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color:
            isDark
                ? AppColors.charcoal.withValues(alpha: 0.5)
                : Colors.white.withValues(alpha: 0.7),
        border: Border(
          right: BorderSide(color: AppColors.borderSubtle(isDark)),
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // App Logo
                _buildAppLogo(),

                // Sections
                ...sections.map((section) => _buildSection(section)),
              ],
            ),
          ),
          // Copyright notice
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Text(
              '© 2026 SmartSantren — All Rights Reserved. Dikembangkan untuk modernisasi pesantren.',
              style: TextStyle(
                fontSize: 8,
                color: isDark ? Colors.white24 : Colors.black38,
                height: 1.3,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // Footer
          if (footer != null) footer!,
        ],
      ),
    );
  }

  Widget _buildAppLogo() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 50, 24, 24),
      child: Row(
        children: [
          const SmartSantrenLogo(width: 38, height: 38),
          AppSpacing.hGapMd,
          Text('SmartSantren', style: AppTypography.brand(isDark: isDark)),
        ],
      ),
    );
  }

  Widget _buildSection(SolariumSidebarSection section) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        if (section.title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 10),
            child: Text(
              section.title!.toUpperCase(),
              style: AppTypography.sectionGroupHeader(isDark: isDark),
            ),
          ),

        // Grouped items container (if section has a group)
        if (section.isGrouped)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceSubtle(isDark),
              borderRadius: AppRadius.radiusMd,
              border: Border.all(color: AppColors.borderSubtle(isDark)),
            ),
            child: Column(
              children: section.items.map((item) => _buildItem(item)).toList(),
            ),
          )
        else
          ...section.items.map((item) => _buildItem(item)),
      ],
    );
  }

  Widget _buildItem(SolariumSidebarItem item) {
    if (item.isExpansion) {
      return _buildExpansionItem(item);
    }

    return Padding(
      padding:
          item.customPadding ??
          const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: InkWell(
        onTap: item.onTap,
        borderRadius: AppRadius.radiusSm,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: AppSpacing.sidebarItemPadding,
          decoration: BoxDecoration(
            color:
                item.isActive
                    ? AppColors.accentSurface(
                      item.activeColor ?? accentColor,
                      isDark,
                    )
                    : Colors.transparent,
            borderRadius: AppRadius.radiusSm,
          ),
          child: Row(
            children: [
              Icon(
                item.icon,
                size: 20,
                color:
                    item.isActive
                        ? (item.activeColor ?? accentColor)
                        : AppColors.textSecondary(isDark),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  item.title,
                  style: AppTypography.bodyMedium(isDark: isDark).copyWith(
                    fontWeight:
                        item.isActive ? FontWeight.w700 : FontWeight.w500,
                    color:
                        item.isActive
                            ? (item.activeColor ??
                                AppColors.textPrimary(isDark))
                            : AppColors.textSecondary(isDark),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExpansionItem(SolariumSidebarItem item) {
    final isAnyActive = item.subItems?.any((s) => s.isActive) ?? false;

    return ExpansionTile(
      leading: Icon(
        item.icon,
        color: isAnyActive ? accentColor : AppColors.textSecondary(isDark),
      ),
      title: Text(
        item.title,
        style: AppTypography.bodyMedium(isDark: isDark).copyWith(
          fontWeight: isAnyActive ? FontWeight.w700 : FontWeight.w500,
          color:
              isAnyActive
                  ? AppColors.textPrimary(isDark)
                  : AppColors.textSecondary(isDark),
        ),
      ),
      iconColor: AppColors.textSecondary(isDark),
      collapsedIconColor: AppColors.textSecondary(isDark),
      shape: const Border(),
      collapsedShape: const Border(),
      initiallyExpanded: isAnyActive,
      children:
          item.subItems?.map((subItem) {
            return ListTile(
              contentPadding: const EdgeInsets.only(left: 64, right: 16),
              title: Text(
                subItem.title,
                style: AppTypography.bodySmall(isDark: isDark).copyWith(
                  fontWeight:
                      subItem.isActive ? FontWeight.w600 : FontWeight.w500,
                  color:
                      subItem.isActive
                          ? AppColors.textPrimary(isDark)
                          : AppColors.textSecondary(isDark),
                ),
              ),
              selected: subItem.isActive,
              onTap: subItem.onTap,
            );
          }).toList() ??
          [],
    );
  }
}

/// A section within the sidebar, optionally with a title and grouped styling.
class SolariumSidebarSection {
  final String? title;
  final List<SolariumSidebarItem> items;
  final bool isGrouped;

  const SolariumSidebarSection({
    this.title,
    required this.items,
    this.isGrouped = false,
  });
}

/// An individual item in the sidebar.
class SolariumSidebarItem {
  final IconData icon;
  final String title;
  final bool isActive;
  final VoidCallback? onTap;
  final Color? activeColor;
  final EdgeInsetsGeometry? customPadding;

  /// If true, this item has expandable sub-items.
  final bool isExpansion;
  final List<SolariumSidebarItem>? subItems;

  const SolariumSidebarItem({
    required this.icon,
    required this.title,
    this.isActive = false,
    this.onTap,
    this.activeColor,
    this.customPadding,
    this.isExpansion = false,
    this.subItems,
  });
}

/// Sidebar footer showing current user info.
class SolariumSidebarUserBadge extends StatelessWidget {
  final String name;
  final String role;
  final bool isDark;
  final Color accentColor;

  const SolariumSidebarUserBadge({
    super.key,
    required this.name,
    required this.role,
    required this.isDark,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceSubtle(isDark),
          borderRadius: AppRadius.radiusMd,
          border: Border.all(color: AppColors.borderSubtle(isDark)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: accentColor.withValues(alpha: 0.15),
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: AppTypography.labelSmall(color: accentColor),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTypography.labelMedium(
                      isDark: isDark,
                    ).copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    role,
                    style: AppTypography.labelSmall(isDark: isDark).copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.textTertiary(isDark),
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
