import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum SolariumAvatarRole { neutral, santri, mentor }

enum SolariumAvatarGender { unknown, male, female }

extension SolariumAvatarGenderParser on SolariumAvatarGender {
  static SolariumAvatarGender fromValue(String? value) {
    final normalized = value?.trim().toLowerCase();
    if (normalized == null || normalized.isEmpty) {
      return SolariumAvatarGender.unknown;
    }
    if (normalized == 'l' ||
        normalized == 'm' ||
        normalized == 'male' ||
        normalized == 'laki-laki' ||
        normalized == 'ustadz') {
      return SolariumAvatarGender.male;
    }
    if (normalized == 'p' ||
        normalized == 'f' ||
        normalized == 'female' ||
        normalized == 'perempuan' ||
        normalized == 'ustadzah') {
      return SolariumAvatarGender.female;
    }
    return SolariumAvatarGender.unknown;
  }
}

class SolariumAvatar extends StatelessWidget {
  final String? photoUrl;
  final String name;
  final double size;
  final bool isDark;
  final Color? accentColor;
  final bool showShadow;
  final double borderRadius;
  final SolariumAvatarRole role;
  final SolariumAvatarGender gender;

  const SolariumAvatar({
    super.key,
    this.photoUrl,
    required this.name,
    this.size = 40,
    required this.isDark,
    this.accentColor,
    this.showShadow = false,
    this.borderRadius = 100,
    this.role = SolariumAvatarRole.neutral,
    this.gender = SolariumAvatarGender.unknown,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveAccent = accentColor ?? const Color(0xFF1B5E20);
    final hasUsablePhoto = _hasUsablePhotoUrl(photoUrl);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow:
            showShadow
                ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
                : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child:
            hasUsablePhoto
                ? CachedNetworkImage(
                  imageUrl: photoUrl!,
                  fit: BoxFit.cover,
                  placeholder:
                      (context, url) =>
                          _buildFallback(effectiveAccent, isLoading: true),
                  errorWidget:
                      (context, url, error) => _buildFallback(effectiveAccent),
                )
                : _buildFallback(effectiveAccent),
      ),
    );
  }

  bool _hasUsablePhotoUrl(String? value) {
    if (value == null || value.trim().isEmpty) return false;
    final uri = Uri.tryParse(value);
    if (uri == null) return false;
    final host = uri.host.toLowerCase();
    return !host.contains('ui-avatars.com');
  }

  Widget _buildFallback(Color color, {bool isLoading = false}) {
    if (isLoading) {
      return _buildInitials(color, true);
    }

    if (role == SolariumAvatarRole.santri ||
        role == SolariumAvatarRole.mentor) {
      return _RoleVectorAvatar(
        role: role,
        gender: gender,
        accentColor: color,
        isDark: isDark,
      );
    }

    return _buildInitials(color, false);
  }

  Widget _buildInitials(Color color, bool isLoading) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors:
              isDark
                  ? [
                    color.withValues(alpha: 0.15),
                    color.withValues(alpha: 0.05),
                  ]
                  : [
                    color.withValues(alpha: 0.1),
                    color.withValues(alpha: 0.05),
                  ],
        ),
      ),
      child: Center(
        child:
            isLoading
                ? SizedBox(
                  width: size * 0.5,
                  height: size * 0.5,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      color.withValues(alpha: 0.5),
                    ),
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

class _RoleVectorAvatar extends StatelessWidget {
  final SolariumAvatarRole role;
  final SolariumAvatarGender gender;
  final Color accentColor;
  final bool isDark;

  const _RoleVectorAvatar({
    required this.role,
    required this.gender,
    required this.accentColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final base = isDark ? const Color(0xFF101D18) : const Color(0xFFEFF7F1);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(base, accentColor, isDark ? 0.28 : 0.16)!, base],
        ),
      ),
      child: CustomPaint(
        painter: _RoleVectorAvatarPainter(
          role: role,
          gender:
              gender == SolariumAvatarGender.unknown
                  ? SolariumAvatarGender.male
                  : gender,
          accentColor: accentColor,
          isDark: isDark,
        ),
      ),
    );
  }
}

class _RoleVectorAvatarPainter extends CustomPainter {
  final SolariumAvatarRole role;
  final SolariumAvatarGender gender;
  final Color accentColor;
  final bool isDark;

  const _RoleVectorAvatarPainter({
    required this.role,
    required this.gender,
    required this.accentColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final mentor = role == SolariumAvatarRole.mentor;
    final female = gender == SolariumAvatarGender.female;
    final paint = Paint()..isAntiAlias = true;

    _drawShoulders(canvas, size, paint, mentor, female);
    if (female) {
      _drawFemaleAvatar(canvas, size, paint, mentor);
    } else {
      _drawMaleAvatar(canvas, size, paint, mentor);
    }

    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.035
      ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.08);
    canvas.drawCircle(
      Offset(w / 2, h / 2),
      w / 2 - paint.strokeWidth / 2,
      paint,
    );
  }

  void _drawShoulders(
    Canvas canvas,
    Size size,
    Paint paint,
    bool mentor,
    bool female,
  ) {
    final w = size.width;
    final h = size.height;
    final clothing =
        mentor
            ? Color.lerp(
              accentColor,
              isDark ? Colors.white : Colors.black,
              0.16,
            )!
            : accentColor;
    paint.style = PaintingStyle.fill;
    paint.color = clothing.withValues(alpha: isDark ? 0.9 : 0.86);
    final shoulderPath =
        Path()
          ..moveTo(w * 0.16, h)
          ..cubicTo(w * 0.2, h * 0.76, w * 0.32, h * 0.66, w * 0.5, h * 0.66)
          ..cubicTo(w * 0.68, h * 0.66, w * 0.8, h * 0.76, w * 0.84, h)
          ..close();
    canvas.drawPath(shoulderPath, paint);

    paint.color = (female ? Colors.white : const Color(0xFFF6F0E8)).withValues(
      alpha: isDark ? 0.82 : 0.94,
    );
    final collar =
        Path()
          ..moveTo(w * 0.38, h * 0.69)
          ..lineTo(w * 0.5, h * 0.84)
          ..lineTo(w * 0.62, h * 0.69)
          ..quadraticBezierTo(w * 0.5, h * 0.74, w * 0.38, h * 0.69);
    canvas.drawPath(collar, paint);
  }

  void _drawFemaleAvatar(Canvas canvas, Size size, Paint paint, bool mentor) {
    final w = size.width;
    final h = size.height;
    final hijabColor =
        mentor
            ? Color.lerp(accentColor, const Color(0xFF22352D), 0.3)!
            : Color.lerp(accentColor, const Color(0xFF1A6B54), 0.18)!;
    final skin = const Color(0xFFEBC2A3);
    final line = const Color(0xFF2E3A32);

    paint
      ..style = PaintingStyle.fill
      ..color = hijabColor;
    final outerHijab =
        Path()
          ..moveTo(w * 0.5, h * 0.11)
          ..cubicTo(w * 0.25, h * 0.14, w * 0.16, h * 0.38, w * 0.19, h * 0.66)
          ..cubicTo(w * 0.22, h * 0.86, w * 0.36, h * 0.96, w * 0.5, h * 0.97)
          ..cubicTo(w * 0.64, h * 0.96, w * 0.78, h * 0.86, w * 0.81, h * 0.66)
          ..cubicTo(w * 0.84, h * 0.38, w * 0.75, h * 0.14, w * 0.5, h * 0.11)
          ..close();
    canvas.drawPath(outerHijab, paint);

    paint.color = Color.lerp(hijabColor, Colors.white, isDark ? 0.1 : 0.2)!;
    final innerFrame =
        Path()
          ..moveTo(w * 0.5, h * 0.21)
          ..cubicTo(w * 0.34, h * 0.22, w * 0.27, h * 0.36, w * 0.28, h * 0.51)
          ..cubicTo(w * 0.3, h * 0.7, w * 0.4, h * 0.78, w * 0.5, h * 0.78)
          ..cubicTo(w * 0.6, h * 0.78, w * 0.7, h * 0.7, w * 0.72, h * 0.51)
          ..cubicTo(w * 0.73, h * 0.36, w * 0.66, h * 0.22, w * 0.5, h * 0.21)
          ..close();
    canvas.drawPath(innerFrame, paint);

    paint.color = skin;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.48),
        width: w * 0.4,
        height: h * 0.43,
      ),
      paint,
    );

    _drawFace(canvas, size, paint, line, mentor: mentor, female: true);

    if (mentor) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.018
        ..color = line.withValues(alpha: 0.7);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.42, h * 0.47),
          width: w * 0.12,
          height: h * 0.08,
        ),
        paint,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.58, h * 0.47),
          width: w * 0.12,
          height: h * 0.08,
        ),
        paint,
      );
      canvas.drawLine(
        Offset(w * 0.48, h * 0.47),
        Offset(w * 0.52, h * 0.47),
        paint,
      );
    }

    paint
      ..style = PaintingStyle.fill
      ..color = Colors.white.withValues(alpha: isDark ? 0.78 : 0.9);
    canvas.drawCircle(Offset(w * 0.65, h * 0.79), w * 0.045, paint);
    paint.color = accentColor.withValues(alpha: 0.92);
    canvas.drawCircle(Offset(w * 0.65, h * 0.79), w * 0.024, paint);
  }

  void _drawMaleAvatar(Canvas canvas, Size size, Paint paint, bool mentor) {
    final w = size.width;
    final h = size.height;
    final skin = const Color(0xFFEBC2A3);
    final skinShadow = const Color(0xFFD69C7F);
    final line = const Color(0xFF2E3A32);

    paint
      ..style = PaintingStyle.fill
      ..color = skinShadow;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.27, h * 0.49),
        width: w * 0.075,
        height: h * 0.12,
      ),
      paint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.73, h * 0.49),
        width: w * 0.075,
        height: h * 0.12,
      ),
      paint,
    );

    paint.color = skin;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.5),
        width: w * 0.43,
        height: h * 0.44,
      ),
      paint,
    );

    paint.color = const Color(0xFF151816);
    final cap = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.25, h * 0.16, w * 0.5, h * 0.23),
      Radius.circular(w * 0.075),
    );
    canvas.drawRRect(cap, paint);
    paint.color = const Color(0xFF080A09);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.27, h * 0.31, w * 0.46, h * 0.075),
        Radius.circular(w * 0.03),
      ),
      paint,
    );
    paint.color = Colors.white.withValues(alpha: 0.12);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.31, h * 0.2, w * 0.38, h * 0.035),
        Radius.circular(w * 0.02),
      ),
      paint,
    );

    if (mentor) {
      paint
        ..style = PaintingStyle.fill
        ..color = const Color(0xFF2B201B).withValues(alpha: 0.9);
      final beard =
          Path()
            ..moveTo(w * 0.32, h * 0.56)
            ..quadraticBezierTo(w * 0.5, h * 0.79, w * 0.68, h * 0.56)
            ..quadraticBezierTo(w * 0.64, h * 0.74, w * 0.5, h * 0.79)
            ..quadraticBezierTo(w * 0.36, h * 0.74, w * 0.32, h * 0.56)
            ..close();
      canvas.drawPath(beard, paint);
    }

    _drawFace(canvas, size, paint, line, mentor: mentor, female: false);
  }

  void _drawFace(
    Canvas canvas,
    Size size,
    Paint paint,
    Color line, {
    required bool mentor,
    required bool female,
  }) {
    final w = size.width;
    final h = size.height;
    paint
      ..style = PaintingStyle.fill
      ..color = line;
    canvas.drawCircle(Offset(w * 0.42, h * 0.47), w * 0.018, paint);
    canvas.drawCircle(Offset(w * 0.58, h * 0.47), w * 0.018, paint);

    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.018
      ..strokeCap = StrokeCap.round
      ..color = line.withValues(alpha: 0.72);
    final smile =
        Path()
          ..moveTo(w * 0.44, h * (female ? 0.58 : 0.6))
          ..quadraticBezierTo(
            w * 0.5,
            h * (mentor ? 0.64 : 0.65),
            w * 0.56,
            h * (female ? 0.58 : 0.6),
          );
    canvas.drawPath(smile, paint);

    if (!female && mentor) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.016
        ..color = Colors.white.withValues(alpha: 0.22);
      canvas.drawLine(
        Offset(w * 0.41, h * 0.54),
        Offset(w * 0.59, h * 0.54),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RoleVectorAvatarPainter oldDelegate) {
    return oldDelegate.role != role ||
        oldDelegate.gender != gender ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.isDark != isDark;
  }
}
