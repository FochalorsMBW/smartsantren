import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/smartsantren_logo.dart';
import '../../../../core/widgets/solarium_card.dart';
import '../../../../core/widgets/solarium_toast.dart';
import '../cubit/auth_cubit.dart';

class ForcedPasswordChangePage extends StatefulWidget {
  const ForcedPasswordChangePage({super.key});

  @override
  State<ForcedPasswordChangePage> createState() =>
      _ForcedPasswordChangePageState();
}

class _ForcedPasswordChangePageState extends State<ForcedPasswordChangePage> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmationController = TextEditingController();
  bool _isSubmitting = false;
  bool _obscureCurrent = true;
  bool _obscureNew = true;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSubmitting = true);
    final success = await context.read<AuthCubit>().changePassword(
      currentPassword: _currentController.text,
      newPassword: _newController.text,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (!success) {
      AppPopup.error(
        context,
        'Password lama tidak sesuai atau password baru tidak valid.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground(isDark),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                children: [
                  const SmartSantrenLogo(width: 88, height: 88),
                  const SizedBox(height: 20),
                  Text(
                    'Ganti Password Sementara',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Buat password pribadi sebelum mengakses SmartSantren.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary(isDark),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SolariumCard(
                    margin: EdgeInsets.zero,
                    glassVariant: SolariumGlassVariant.modal,
                    enableBlur: true,
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          _passwordField(
                            controller: _currentController,
                            label: 'Password sementara',
                            obscure: _obscureCurrent,
                            onToggle:
                                () => setState(
                                  () => _obscureCurrent = !_obscureCurrent,
                                ),
                          ),
                          const SizedBox(height: 14),
                          _passwordField(
                            controller: _newController,
                            label: 'Password baru',
                            obscure: _obscureNew,
                            onToggle:
                                () =>
                                    setState(() => _obscureNew = !_obscureNew),
                            validator: (value) {
                              if ((value ?? '').length < 12) {
                                return 'Minimal 12 karakter';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          _passwordField(
                            controller: _confirmationController,
                            label: 'Konfirmasi password baru',
                            obscure: _obscureNew,
                            validator:
                                (value) =>
                                    value != _newController.text
                                        ? 'Konfirmasi password tidak sama'
                                        : null,
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: FilledButton.icon(
                              onPressed: _isSubmitting ? null : _submit,
                              icon:
                                  _isSubmitting
                                      ? const SizedBox.square(
                                        dimension: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                      : const Icon(Icons.lock_reset_rounded),
                              label: const Text('Simpan Password Baru'),
                              style: FilledButton.styleFrom(
                                backgroundColor: accent,
                                foregroundColor: AppColors.onAccent(accent),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed:
                                _isSubmitting
                                    ? null
                                    : () => context.read<AuthCubit>().logout(),
                            child: const Text('Keluar'),
                          ),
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
    );
  }

  Widget _passwordField({
    required TextEditingController controller,
    required String label,
    required bool obscure,
    VoidCallback? onToggle,
    String? Function(String?)? validator,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      autofillHints: const [AutofillHints.password],
      validator:
          validator ??
          (value) => (value ?? '').isEmpty ? 'Field ini wajib diisi' : null,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.surfaceControl(isDark),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.border(isDark)),
        ),
        suffixIcon:
            onToggle == null
                ? null
                : IconButton(
                  onPressed: onToggle,
                  tooltip:
                      obscure ? 'Tampilkan password' : 'Sembunyikan password',
                  icon: Icon(
                    obscure
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                  ),
                ),
      ),
    );
  }
}
