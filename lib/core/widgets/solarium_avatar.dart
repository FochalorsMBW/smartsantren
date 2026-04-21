import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SolariumAvatar extends StatelessWidget {
  final String? photoUrl;
  final String name;
  final double size;
  final bool isDark;
  final Color? accentColor;
  final bool showShadow;
  final double borderRadius;

  const SolariumAvatar({
    super.key,
    this.photoUrl,
    required this.name,
    this.size = 40,
    required this.isDark,
    this.accentColor,
    this.showShadow = false,
    this.borderRadius = 100,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveAccent = accentColor ?? const Color(0xFF1B5E20);
    
    // Get Initials
    final initials = _getInitials(name);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: showShadow ? [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ] : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: photoUrl != null && photoUrl!.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: photoUrl!,
                fit: BoxFit.cover,
                placeholder: (context, url) => _buildInitials(effectiveAccent, true),
                errorWidget: (context, url, error) => _buildInitials(effectiveAccent, false),
              )
            : _buildInitials(effectiveAccent, false),
      ),
    );
  }

  Widget _buildInitials(Color color, bool isLoading) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [color.withValues(alpha: 0.15), color.withValues(alpha: 0.05)]
              : [color.withValues(alpha: 0.1), color.withValues(alpha: 0.05)],
        ),
      ),
      child: Center(
        child: isLoading
            ? SizedBox(
                width: size * 0.5,
                height: size * 0.5,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(color.withValues(alpha: 0.5)),
                ),
              )
            : Text(
                _getInitials(name),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: size * 0.35,
                  fontWeight: FontWeight.w900,
                  color: color,
                  letterSpacing: -0.5,
                ),
              ),
      ),
    );
  }

  String _getInitials(String input) {
    if (input.isEmpty) return '??';
    final parts = input.trim().split(' ');
    if (parts.length > 1) {
      return (parts[0][0] + parts[parts.length - 1][0]).toUpperCase();
    }
    return parts[0].substring(0, input.length >= 2 ? 2 : 1).toUpperCase();
  }
}
