import 'package:flutter/material.dart';

import '../theme/app_typography.dart';
import '../l10n/app_language.dart';

/// Line of text in place of a part of a screen that is empty or could not be
/// loaded.
class AppInlineNote extends StatelessWidget {
  final String text;

  /// Adds a "Try again" action.
  final VoidCallback? onRetry;

  const AppInlineNote(this.text, {super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(text, style: AppTypography.stateMessage)),
        if (onRetry != null)
          TextButton(
            onPressed: onRetry,
            child: Text(t('Try again'), style: AppTypography.stateAction),
          ),
      ],
    );
  }
}
