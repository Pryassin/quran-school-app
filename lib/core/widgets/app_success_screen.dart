import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../l10n/app_language.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Shown after something was sent, from the Figma frame "Submission
/// confirmation".
class AppSuccessScreen extends StatelessWidget {
  final String message;
  final String actionLabel;

  /// Leaves the screen. There is no page behind it to go back to.
  final VoidCallback onDone;

  const AppSuccessScreen({
    super.key,
    required this.message,
    required this.actionLabel,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onDone();
      },
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 140, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 120,
                    height: 120,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryGreen.withValues(alpha: 0.1),
                      border: Border.all(
                        color: AppColors.primaryGreen,
                        width: 2,
                      ),
                    ),
                    child: SvgPicture.asset(
                      'assets/icons/check_large.svg',
                      colorFilter: AppColors.greenIconFilter,
                      width: 33,
                      height: 25.5,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  t('Well Submitted'),
                  textAlign: TextAlign.center,
                  style: AppTypography.confirmationTitle,
                ),
                const SizedBox(height: 14),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: AppTypography.stateMessage.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Center(
                  child: TextButton(
                    onPressed: onDone,
                    style: TextButton.styleFrom(
                      // 8 px above the text as in Figma; the rest of the
                      // 48 px touch area is below it.
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
                      minimumSize: const Size(48, 48),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.standard,
                      textStyle: AppTypography.stateAction,
                    ),
                    child: Text(actionLabel, style: AppTypography.stateAction),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
