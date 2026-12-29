import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../network/api_error.dart';
import 'app_state_message.dart';

/// Shown below the screen header when its content could not be loaded.
class AppLoadError extends StatelessWidget {
  final Object? error;

  /// Explains any problem other than a missing connection.
  final String message;
  final VoidCallback onRetry;

  const AppLoadError({
    super.key,
    required this.error,
    required this.message,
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
        title: isOffline
            ? t('No internet connexion')
            : t('Something went wrong'),
        message: isOffline
            ? t('There is no internet connection try again later')
            : message,
        actionLabel: t('Try again'),
        onAction: onRetry,
      ),
    );
  }
}
