import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Centered screen title with a back arrow. Figma: 72 px high below the
/// status bar, with the 24 px arrow and title 16 px from its top.
class AppScreenHeader extends StatelessWidget {
  final String title;
  final VoidCallback onBack;

  const AppScreenHeader({super.key, required this.title, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      // The 48 px arrow button leaves 12 px around the 24 px arrow.
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 20),
      child: Row(
        children: [
          AppBackButton(onPressed: onBack),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.screenTitle,
            ),
          ),
          // Same width as the arrow button, so the title stays centered.
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}

/// Back arrow: 24 px, inside a 48 px touch area.
class AppBackButton extends StatelessWidget {
  final VoidCallback onPressed;

  /// "Back" by default.
  final String? tooltip;

  const AppBackButton({super.key, required this.onPressed, this.tooltip});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip ?? MaterialLocalizations.of(context).backButtonTooltip,
      icon: Image.asset(
        'assets/icons/arrow_left.png',
        width: 24,
        height: 24,
        color: AppColors.assignmentText,
      ),
    );
  }
}
