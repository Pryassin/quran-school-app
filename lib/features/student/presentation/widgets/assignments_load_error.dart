import 'package:flutter/material.dart';

import '../../../../core/widgets/app_state_message.dart';

/// Shown below the screen header when the assignments could not be loaded.
class AssignmentsLoadError extends StatelessWidget {
  final VoidCallback onRetry;

  const AssignmentsLoadError({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 108, bottom: 24),
      child: AppStateMessage(
        imagePath: 'assets/images/state_no_internet.png',
        imageSize: const Size(233, 252),
        title: 'No internet connexion',
        message: 'There is no internet connection try again later',
        actionLabel: 'Try again',
        onAction: onRetry,
      ),
    );
  }
}
