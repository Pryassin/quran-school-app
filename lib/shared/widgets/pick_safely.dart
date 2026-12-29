import 'package:flutter/material.dart';

import '../../core/l10n/app_language.dart';
import '../../core/widgets/app_messenger.dart';
import '../models/homework_exception.dart';

/// Runs [pick] and tells the person if a file could not be chosen.
Future<void> pickSafely(
  BuildContext context,
  Future<void> Function() pick,
) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await pick();
  } on Exception catch (error) {
    messenger.showMessage(
      error is HomeworkException
          ? error.message
          : t('Could not open the file. Try again.'),
    );
  }
}
