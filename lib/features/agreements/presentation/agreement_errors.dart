import 'package:dio/dio.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/network/api_error.dart';

/// Explains why a decision was not saved.
String describeAgreementError(DioException error) {
  if (error.isConnectionProblem) {
    return t("Can't connect. Check your internet and try again.");
  }
  return switch (error.code) {
    'Agreement.OldText' => t(
      'This text has changed. Update the app and read it again.',
    ),
    'Agreement.AlreadyAgreed' => t('This child is already in your agreements.'),
    _ => t('Something went wrong. Try again.'),
  };
}
