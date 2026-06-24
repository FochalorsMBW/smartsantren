import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/access/app_access_policy.dart';
import 'package:smartsantren/core/widgets/solarium_toast.dart';
import 'package:smartsantren/core/widgets/smartsantren_logo.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

const bool _showDemoLogin = bool.fromEnvironment(
  'SHOW_DEMO_LOGIN',
  defaultValue: kDebugMode,
);

/// Login Page V2 — Premium first impression with staggered entrance animations,
/// morphing login button, error shake, and animated background.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  // ─── Staggered Entrance Animations ──────────────────────────────────────
  late AnimationController _entranceController;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _cardOpacity;
  late Animation<Offset> _cardSlide;
  late Animation<double> _field1Opacity;
  late Animation<double> _field2Opacity;
  late Animation<double> _buttonOpacity;
  late Animation<double> _quickFillOpacity;

  // ─── Background Orb Pulse ──────────────────────────────────────────────
  late AnimationController _orbController;
  late Animation<double> _orbPulse;

  // ─── Error Shake ───────────────────────────────────────────────────────
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  // ─── Focus glow ────────────────────────────────────────────────────────
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  bool _emailHasFocus = false;
  bool _passwordHasFocus = false;

  @override
  void initState() {
    super.initState();

    // Entrance Animation (1200ms total with staggered intervals)
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _logoScale = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.35, curve: Curves.elasticOut),
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.2, curve: Curves.easeOut),
      ),
    );

    _cardOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.15, 0.45, curve: Curves.easeOut),
      ),
    );

    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.15, 0.5, curve: Curves.easeOutCubic),
      ),
    );

    _field1Opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.35, 0.55, curve: Curves.easeOut),
      ),
    );

    _field2Opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.45, 0.65, curve: Curves.easeOut),
      ),
    );

    _buttonOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.55, 0.75, curve: Curves.easeOut),
      ),
    );

    _quickFillOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
      ),
    );

    // Orb Pulse
    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _orbPulse = Tween<double>(
      begin: 0.85,
      end: 1.15,
    ).animate(CurvedAnimation(parent: _orbController, curve: Curves.easeInOut));

    // Error Shake
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );

    // Focus listeners
    _emailFocus.addListener(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _emailHasFocus = _emailFocus.hasFocus);
        }
      });
    });
    _passwordFocus.addListener(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _passwordHasFocus = _passwordFocus.hasFocus);
        }
      });
    });

    // Start entrance
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        _entranceController.forward();
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _entranceController.dispose();
    _orbController.dispose();
    _shakeController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _onLoginPressed() {
    if (_formKey.currentState?.validate() ?? false) {
      HapticFeedback.mediumImpact();
      context.read<AuthCubit>().login(
        _emailController.text.trim(),
        _passwordController.text,
      );
    } else {
      // Shake animation on validation failure
      HapticFeedback.heavyImpact();
      _shakeController.reset();
      _shakeController.forward();
    }
  }

  void _fillQuickLogin(String email) {
    HapticFeedback.selectionClick();
    _emailController.text = email;
    _passwordController.text = 'password123';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = theme.colorScheme.primary;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            HapticFeedback.heavyImpact();
            _shakeController.reset();
            _shakeController.forward();
            AppPopup.error(context, state.message);
          }
        },
        child: AnimatedBuilder(
          animation: _entranceController,
          builder: (context, _) {
            return Stack(
              children: [
                // ─── Animated Background ──────────────────────────────────
                _buildAnimatedBackground(isDark, accentColor),

                // ─── Content ──────────────────────────────────────────────
                SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 32,
                      ),
                      child: Column(
                        children: [
                          _buildLogoSection(isDark, accentColor),
                          const SizedBox(height: 40),
                          _buildLoginCard(context, isDark, size, accentColor),
                          if (_showDemoLogin) ...[
                            const SizedBox(height: 24),
                            _buildQuickFill(isDark, accentColor),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildAnimatedBackground(bool isDark, Color accentColor) {
    return Stack(
      children: [
        // Base gradient
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient:
                  isDark
                      ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF1C1917),
                          Color(0xFF252220),
                          Color(0xFF1C1917),
                        ],
                      )
                      : const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFF8FAFC),
                          Color(0xFFF0FDF4),
                          Color(0xFFFFF8E7),
                          Color(0xFFF8FAFC),
                        ],
                        stops: [0.0, 0.35, 0.7, 1.0],
                      ),
            ),
          ),
        ),

        // Pulsing orbs
        AnimatedBuilder(
          animation: _orbPulse,
          builder: (context, _) {
            return Stack(
              children: [
                Positioned(
                  top: -90,
                  left: -70,
                  child: Transform.scale(
                    scale: _orbPulse.value,
                    child: _ambientOrb(
                      size: 300,
                      color:
                          isDark
                              ? accentColor.withValues(alpha: 0.3)
                              : accentColor.withValues(alpha: 0.1),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -70,
                  right: -90,
                  child: Transform.scale(
                    scale: 2.0 - _orbPulse.value,
                    child: _ambientOrb(
                      size: 260,
                      color:
                          isDark
                              ? const Color(0xFF2E7D32).withValues(alpha: 0.2)
                              : const Color(0xFFFCD34D).withValues(alpha: 0.35),
                    ),
                  ),
                ),
                Positioned(
                  top: 300,
                  right: -30,
                  child: Transform.scale(
                    scale: _orbPulse.value * 0.9 + 0.1,
                    child: _ambientOrb(
                      size: 140,
                      color:
                          isDark
                              ? Colors.white.withValues(alpha: 0.03)
                              : const Color(0xFF6EE7B7).withValues(alpha: 0.25),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _ambientOrb({required double size, required Color color}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0.0)],
          stops: const [0.2, 1.0],
        ),
      ),
    );
  }

  Widget _buildLogoSection(bool isDark, Color accentColor) {
    return Opacity(
      opacity: _logoOpacity.value,
      child: Transform.scale(
        scale: _logoScale.value,
        child: Column(
          children: [
            const SmartSantrenLogo(showWordmark: true, width: 160, height: 160),
            const SizedBox(height: 6),
            Text(
              'Portal Akademik Pesantren Modern',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: isDark ? Colors.grey.shade400 : const Color(0xFF78716C),
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginCard(
    BuildContext context,
    bool isDark,
    Size size,
    Color accentColor,
  ) {
    return AnimatedBuilder(
      animation: _shakeController,
      builder: (context, child) {
        // Shake offset: sin wave that decays
        final shakeOffset =
            _shakeAnimation.value > 0
                ? math.sin(_shakeAnimation.value * math.pi * 4) *
                    8 *
                    (1 - _shakeAnimation.value)
                : 0.0;

        return Transform.translate(
          offset: Offset(shakeOffset, 0),
          child: child,
        );
      },
      child: SlideTransition(
        position: _cardSlide,
        child: Opacity(
          opacity: _cardOpacity.value,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                width: size.width > 480 ? 460 : double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color:
                      isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : Colors.white.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color:
                        isDark
                            ? Colors.white.withValues(alpha: 0.1)
                            : Colors.white.withValues(alpha: 0.9),
                    width: 1.5,
                  ),
                  boxShadow:
                      isDark
                          ? []
                          : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 40,
                              offset: const Offset(0, 12),
                            ),
                          ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Masuk ke Akun Anda',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color:
                              isDark ? Colors.white : const Color(0xFF1C1917),
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Gunakan email dan password yang terdaftar.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color:
                              isDark
                                  ? Colors.grey.shade400
                                  : const Color(0xFF78716C),
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Email Field (staggered)
                      Opacity(
                        opacity: _field1Opacity.value,
                        child: _buildFocusField(
                          controller: _emailController,
                          focusNode: _emailFocus,
                          hasFocus: _emailHasFocus,
                          label: 'Email',
                          icon: Icons.email_outlined,
                          isDark: isDark,
                          accentColor: accentColor,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Email wajib diisi';
                            }
                            if (!v.contains('@')) {
                              return 'Format email tidak valid';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Password Field (staggered)
                      Opacity(
                        opacity: _field2Opacity.value,
                        child: _buildFocusField(
                          controller: _passwordController,
                          focusNode: _passwordFocus,
                          hasFocus: _passwordHasFocus,
                          label: 'Password',
                          icon: Icons.lock_outline,
                          isDark: isDark,
                          accentColor: accentColor,
                          obscureText: _obscurePassword,
                          suffixIcon: IconButton(
                            icon: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                key: ValueKey(_obscurePassword),
                                size: 20,
                              ),
                            ),
                            onPressed:
                                () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Password wajib diisi';
                            }
                            if (v.length < 6) {
                              return 'Password minimal 6 karakter';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Forgot password
                      Opacity(
                        opacity: _field2Opacity.value,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed:
                                () => AppPopup.info(
                                  context,
                                  'Reset password dikelola admin pondok. Hubungi administrator untuk bantuan akses.',
                                ),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 4,
                              ),
                            ),
                            child: Text(
                              'Lupa Password?',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: accentColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Login Button (morphing)
                      Opacity(
                        opacity: _buttonOpacity.value,
                        child: _MorphingLoginButton(
                          isDark: isDark,
                          accentColor: accentColor,
                          onPressed: _onLoginPressed,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Zero-gadget account policy note
                      Opacity(
                        opacity: _buttonOpacity.value,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(
                              alpha: isDark ? 0.12 : 0.08,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: accentColor.withValues(alpha: 0.18),
                            ),
                          ),
                          child: Text(
                            'Akun santri dibuat oleh admin atau mentor.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color:
                                  isDark
                                      ? Colors.white.withValues(alpha: 0.72)
                                      : const Color(0xFF3F3A34),
                              height: 1.35,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFocusField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required bool hasFocus,
    required String label,
    required IconData icon,
    required bool isDark,
    required Color accentColor,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow:
            hasFocus
                ? [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 2),
                  ),
                ]
                : [],
      ),
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: keyboardType,
        obscureText: obscureText,
        style: GoogleFonts.plusJakartaSans(fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            child: Icon(icon, size: 20, color: hasFocus ? accentColor : null),
          ),
          suffixIcon: suffixIcon,
          filled: true,
          fillColor:
              isDark
                  ? Colors.white.withValues(alpha: hasFocus ? 0.1 : 0.06)
                  : Colors.white.withValues(alpha: hasFocus ? 1.0 : 0.9),
        ),
        validator: validator,
      ),
    );
  }

  Widget _buildQuickFill(bool isDark, Color accentColor) {
    return Opacity(
      opacity: _quickFillOpacity.value,
      child: Column(
        children: [
          Text(
            '— Akses demo cepat —',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: isDark ? Colors.grey.shade500 : const Color(0xFFA8A29E),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              _quickPill(
                'Admin',
                Icons.admin_panel_settings_outlined,
                () => _fillQuickLogin('admin@smartsantren.id'),
                accentColor,
                isDark,
              ),
              _quickPill(
                'Mentor',
                Icons.school_outlined,
                () => _fillQuickLogin('mentor@smartsantren.id'),
                accentColor,
                isDark,
              ),
              if (AppAccessPolicy.showSantriDemoLogin)
                _quickPill(
                  'Santri',
                  Icons.person_outlined,
                  () => _fillQuickLogin('santri@smartsantren.id'),
                  accentColor,
                  isDark,
                ),
            ],
          ),
          if (!AppAccessPolicy.showSantriDemoLogin) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Mode santri diarsipkan mengikuti kebijakan zero gadget.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color:
                      isDark
                          ? Colors.white.withValues(alpha: 0.42)
                          : Colors.black.withValues(alpha: 0.38),
                  height: 1.35,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _quickPill(
    String label,
    IconData icon,
    VoidCallback onTap,
    Color color,
    bool isDark,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: isDark ? 0.15 : 0.08),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Morphing login button that transforms between states:
/// Normal → Loading (shrinks to circle with spinner) → Success (checkmark)
class _MorphingLoginButton extends StatelessWidget {
  final bool isDark;
  final Color accentColor;
  final VoidCallback onPressed;

  const _MorphingLoginButton({
    required this.isDark,
    required this.accentColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          height: 54,
          width: isLoading ? 54 : double.infinity,
          alignment: Alignment.center,
          child: SizedBox(
            width: isLoading ? 54 : double.infinity,
            height: 54,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOut,
              child:
                  isLoading
                      ? Container(
                        key: const ValueKey('loading'),
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: accentColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: accentColor.withValues(alpha: 0.35),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Padding(
                          padding: EdgeInsets.all(14),
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        ),
                      )
                      : FilledButton(
                        key: const ValueKey('button'),
                        style: FilledButton.styleFrom(
                          backgroundColor: accentColor,
                          foregroundColor:
                              Theme.of(context).colorScheme.onPrimary,
                          minimumSize: const Size(double.infinity, 54),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        onPressed: onPressed,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Masuk Sekarang',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded, size: 18),
                          ],
                        ),
                      ),
            ),
          ),
        );
      },
    );
  }
}
