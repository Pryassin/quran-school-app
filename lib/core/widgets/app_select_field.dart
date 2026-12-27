import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'app_card.dart';
import 'app_chevron.dart';

/// Labeled field that opens a list or a calendar. Figma: 343 x 56.
class AppSelectField extends StatelessWidget {
  final String label;

  /// Shown while [value] is null.
  final String hint;
  final String? value;

  /// Null when the value cannot be changed.
  final VoidCallback? onTap;

  const AppSelectField({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(label, style: AppTypography.listBody),
        AppCard(
          onTap: onTap,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value ?? hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.answerTitle.copyWith(
                    color: value == null ? AppColors.fieldHint : null,
                  ),
                ),
              ),
              if (onTap != null)
                const RotatedBox(
                  quarterTurns: 1,
                  child: AppChevron(color: AppColors.primaryGreen),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
