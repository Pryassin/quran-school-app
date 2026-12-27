import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../../core/network/api_error.dart';
import '../../../../core/widgets/app_state_message.dart';

/// Shown below the screen header when the assignments could not be loaded.
class AssignmentsLoadError extends StatelessWidget {
  final Object? error;
  final VoidCallback onRetry;

  const AssignmentsLoadError({
    super.key,
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final error = this.error;
    final isOffline = error is DioException && error.isConnectionProblem;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 108, bottom: 24),
      child: AppStateMessage(
        imagePath: 'assets/images/state_no_internet.png',
        imageSize: const Size(233, 252),
        title: isOffline ? 'No internet connexion' : 'Something went wrong',
        message: isOffline
            ? 'There is no internet connection try again later'
            : 'Your assignments could not be loaded',
        actionLabel: 'Try again',
        onAction: onRetry,
      ),
    );
  }
}
