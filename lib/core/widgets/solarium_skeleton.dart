import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Membungkus [Skeletonizer] standar dengan konfigurasi warna
/// khas Solarium (mendukung Dark Mode dan Light Mode).
class SolariumSkeleton extends StatelessWidget {
  final bool enabled;
  final Widget child;

  const SolariumSkeleton({Key? key, required this.enabled, required this.child})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SkeletonizerConfig(
      data: SkeletonizerConfigData(
        effect: ShimmerEffect(
          baseColor: isDark ? Colors.white10 : Colors.grey.shade300,
          highlightColor: isDark ? Colors.white24 : Colors.grey.shade100,
          duration: const Duration(seconds: 2),
        ),
        textBorderRadius: TextBoneBorderRadius(BorderRadius.circular(4)),
        ignoreContainers: false,
      ),
      child: Skeletonizer(enabled: enabled, child: child),
    );
  }
}
