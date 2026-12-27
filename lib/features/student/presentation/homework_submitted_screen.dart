import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

/// Shown after homework was sent, from the Figma frame
/// "Submission confirmation".
class HomeworkSubmittedScreen extends StatelessWidget {
  const HomeworkSubmittedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void goHome() => context.go('/student');

    return PopScope(
      // There is no page behind this one, so "back" also goes home.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) goHome();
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
                      width: 33,
                      height: 25.5,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Well Submitted',
                  textAlign: TextAlign.center,
                  style: AppTypography.confirmationTitle,
                ),
                const SizedBox(height: 14),
                Text(
                  'Your work has been successfully submitted',
                  textAlign: TextAlign.center,
                  style: AppTypography.stateMessage.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Center(
                  child: TextButton(
                    onPressed: goHome,
                    style: TextButton.styleFrom(
                      // 8 px above the text as in Figma; the rest of the
                      // 48 px touch area is below it.
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
                      minimumSize: const Size(48, 48),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.standard,
                      textStyle: AppTypography.stateAction,
                    ),
                    child: const Text(
                      'Back to home',
                      style: AppTypography.stateAction,
                    ),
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
