import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Like AppWideButton with only a border, for the less important action.
class AppOutlineButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  /// Green by default.
  final Color? color;
  final IconData? icon;

  const AppOutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? AppColors.primaryGreen;
    final icon = this.icon;
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color),
        minimumSize: const Size(double.infinity, 40),
        tapTargetSize: MaterialTapTargetSize.padded,
        visualDensity: VisualDensity.standard,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          if (icon != null) Icon(icon, size: 18, color: color),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppTypography.wideButtonLabel.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
