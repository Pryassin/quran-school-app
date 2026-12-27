import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/date_format.dart';

/// The day that is shown. Opens a calendar. Figma: 32 high, green text.
class DateChip extends StatelessWidget {
  final DateTime day;
  final VoidCallback? onTap;

  const DateChip({super.key, required this.day, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      iconAlignment: IconAlignment.end,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 32),
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        foregroundColor: AppColors.primaryGreen,
        side: const BorderSide(color: AppColors.heroCardBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      icon: const Icon(Icons.arrow_drop_down),
      label: Text(
        formatLongDate(day),
        style: AppTypography.controlLabel.copyWith(
          color: AppColors.primaryGreen,
        ),
      ),
    );
  }
}
