import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Red line below the fields of a form. Nothing when [message] is null.
class AppFormError extends StatelessWidget {
  final String? message;

  const AppFormError(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    if (message == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Semantics(
        liveRegion: true,
        child: Text(
          message,
          style: AppTypography.loginNote.copyWith(color: AppColors.error),
        ),
      ),
    );
  }
}
