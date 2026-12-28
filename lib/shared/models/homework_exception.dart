import 'package:dio/dio.dart';

import '../../core/l10n/app_language.dart';
import '../../core/network/api_error.dart';

enum HomeworkFailure {
  noConnection,
  alreadySent,
  pastDue,
  fileTooLarge,
  wrongFileType,
  tooManyFiles,
  noSpace,
  unknown,
}

/// Says why a homework could not be sent.
class HomeworkException implements Exception {
  final HomeworkFailure failure;

  const HomeworkException(this.failure);

  factory HomeworkException.from(DioException error) {
    if (error.isConnectionProblem) {
      return const HomeworkException(HomeworkFailure.noConnection);
    }
    return HomeworkException(switch (error.code) {
      'Submission.AlreadySubmitted' => HomeworkFailure.alreadySent,
      'Assignment.PastDueDate' => HomeworkFailure.pastDue,
      'File.TooLarge' => HomeworkFailure.fileTooLarge,
      'File.InvalidType' => HomeworkFailure.wrongFileType,
      'File.QuotaExceeded' || 'File.StorageFull' => HomeworkFailure.noSpace,
      _ => HomeworkFailure.unknown,
    });
  }

  /// What the person reads.
  String get message => switch (failure) {
    HomeworkFailure.noConnection => t(
      "Can't connect. Check your internet and try again.",
    ),
    HomeworkFailure.alreadySent => t('This homework was already sent.'),
    HomeworkFailure.pastDue => t('The deadline has passed.'),
    HomeworkFailure.fileTooLarge => t(
      'This file is too large. The limit is 10 MB.',
    ),
    HomeworkFailure.wrongFileType => t(
      'Only PDF, JPG and PNG files can be sent.',
    ),
    HomeworkFailure.tooManyFiles => t('You can send up to 20 files.'),
    HomeworkFailure.noSpace => t(
      'There is no space left for your files. Tell your school.',
    ),
    HomeworkFailure.unknown => t('Could not send your homework. Try again.'),
  };

  @override
  String toString() => 'HomeworkException: ${failure.name}';
}
