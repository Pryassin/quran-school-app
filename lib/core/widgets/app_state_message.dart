import 'package:flutter/material.dart';

import '../theme/app_typography.dart';

/// Illustration with a title and message, for empty and error screens.
class AppStateMessage extends StatelessWidget {
  final String imagePath;
  final Size imageSize;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const AppStateMessage({
    super.key,
    required this.imagePath,
    required this.imageSize,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final actionLabel = this.actionLabel;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Image.asset(
              imagePath,
              width: imageSize.width,
              height: imageSize.height,
              filterQuality: FilterQuality.medium,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.stateTitle,
          ),
          const SizedBox(height: 2),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.stateMessage,
          ),
          if (actionLabel != null)
            Center(
              child: TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  // 2 px above the text as in Figma; the rest of the 48 px
                  // touch area is below it.
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 28),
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
    );
  }
}
