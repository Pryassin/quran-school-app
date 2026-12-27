import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Quiet action below a button. Figma: underlined text.
class AppTextLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const AppTextLink({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
      child: Text(
        label,
        style: AppTypography.listBody.copyWith(
          color: AppColors.assignmentText,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}
