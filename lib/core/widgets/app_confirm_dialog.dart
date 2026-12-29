import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'app_text_link.dart';
import 'app_wide_button.dart';

/// Asks before something important happens, from the Figma frame "Attendence
/// List popup". True only when the person confirms.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  bool isDestructive = false,
}) async {
  final color = isDestructive ? AppColors.error : AppColors.primaryGreen;
  final isConfirmed = await showDialog<bool>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: AppColors.dialogBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: color),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.stateTitle,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.listBody,
            ),
            const SizedBox(height: 16),
            AppWideButton(
              label: confirmLabel,
              color: isDestructive ? AppColors.errorFill : null,
              onPressed: () => Navigator.pop(context, true),
            ),
            AppTextLink(
              label: cancelLabel ?? t('No, Cancel'),
              onTap: () => Navigator.pop(context, false),
            ),
          ],
        ),
      ),
    ),
  );
  return isConfirmed ?? false;
}
