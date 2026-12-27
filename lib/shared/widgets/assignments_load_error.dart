import 'package:flutter/material.dart';

import '../../core/widgets/app_load_error.dart';

/// Shown below the screen header when the assignments could not be loaded.
class AssignmentsLoadError extends StatelessWidget {
  final Object? error;
  final String message;
  final VoidCallback onRetry;

  const AssignmentsLoadError({
    super.key,
    required this.error,
    this.message = 'Your assignments could not be loaded',
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) =>
      AppLoadError(error: error, message: message, onRetry: onRetry);
}
