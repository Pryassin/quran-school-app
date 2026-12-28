import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'app_spinner.dart';

/// Full-width action at the bottom of a screen. Figma: 40 high, radius 12.
/// Takes up 48 px of height, for a large enough touch area.
class AppWideButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  /// Green by default.
  final Color? color;

  /// Fades the button, shows a spinner and ignores taps.
  final bool isLoading;

  const AppWideButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? AppColors.greenFill;
    final text = Text(
      label,
      style: isLoading
          ? AppTypography.wideButtonLabel.copyWith(
              color: Colors.white.withValues(alpha: 0.8),
            )
          : AppTypography.wideButtonLabel,
    );
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        disabledBackgroundColor: color.withValues(alpha: 0.78),
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 40),
        tapTargetSize: MaterialTapTargetSize.padded,
        visualDensity: VisualDensity.standard,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: isLoading
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppSpinner(),
                const SizedBox(width: 8),
                Flexible(child: text),
              ],
            )
          : text,
    );
  }
}
