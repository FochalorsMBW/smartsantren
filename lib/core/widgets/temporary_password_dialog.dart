import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import 'solarium_card.dart';
import 'solarium_toast.dart';

Future<void> showTemporaryPasswordDialog(
  BuildContext context, {
  required String accountName,
  required String password,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder:
        (dialogContext) => Dialog(
          backgroundColor: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SolariumCard(
              margin: EdgeInsets.zero,
              glassVariant: SolariumGlassVariant.modal,
              enableBlur: true,
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Password Sementara',
                    style: Theme.of(dialogContext).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sampaikan password ini kepada $accountName melalui jalur yang aman. Password hanya ditampilkan pada langkah ini.',
                    style: Theme.of(dialogContext).textTheme.bodyMedium
                        ?.copyWith(color: AppColors.textSecondary(isDark)),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceControl(isDark),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border(isDark)),
                    ),
                    child: SelectableText(
                      password,
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        dialogContext,
                      ).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: password));
                        if (dialogContext.mounted) {
                          AppPopup.success(dialogContext, 'Password disalin.');
                        }
                      },
                      icon: const Icon(Icons.copy_rounded),
                      label: const Text('Salin Password'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('Selesai'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
  );
}
