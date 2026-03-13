import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SolariumFilterPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;

  const SolariumFilterPill({
    Key? key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = isDark ? Colors.greenAccent : const Color(0xFF1B5E20);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: icon != null ? 12 : 16,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color:
                  isSelected
                      ? primaryColor
                      : (isDark
                          ? Colors.white12
                          : Colors.black.withOpacity(0.05)),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color:
                    isSelected
                        ? primaryColor.withOpacity(0.5)
                        : Colors.transparent,
              ),
              boxShadow:
                  isSelected
                      ? [
                        BoxShadow(
                          color: primaryColor.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                      : [],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 14,
                    color:
                        isSelected
                            ? (isDark ? Colors.black87 : Colors.white)
                            : (isDark ? Colors.white70 : Colors.black54),
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color:
                        isSelected
                            ? (isDark ? Colors.black87 : Colors.white)
                            : (isDark ? Colors.white70 : Colors.black54),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
