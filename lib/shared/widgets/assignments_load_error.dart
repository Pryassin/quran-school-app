import 'package:flutter/material.dart';

import '../../core/l10n/app_language.dart';
import '../../core/widgets/app_load_error.dart';

/// Shown below the screen header when the assignments could not be loaded.
class AssignmentsLoadError extends StatelessWidget {
  final Object? error;

  /// About the user's own assignments by default.
  final String? message;
  final VoidCallback onRetry;

  const AssignmentsLoadError({
    super.key,
    required this.error,
    this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) => AppLoadError(
    error: error,
    message: message ?? t('Your assignments could not be loaded'),
    onRetry: onRetry,
  );
}
