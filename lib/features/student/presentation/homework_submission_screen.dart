import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/widgets/app_button_page.dart';
import '../../../core/widgets/app_messenger.dart';
import '../../../core/widgets/app_screen_header.dart';
import '../../../core/widgets/app_wide_button.dart';
import '../../../shared/providers/homework_draft_provider.dart';
import '../../../shared/widgets/homework_upload_box.dart';
import 'widgets/homework_answer_field.dart';
import 'widgets/pending_assignment_view.dart';

/// First step of sending homework, from the Figma frame "HW Submission".
class HomeworkSubmissionScreen extends ConsumerWidget {
  final String assignmentId;

  const HomeworkSubmissionScreen({super.key, required this.assignmentId});

  void _continue(BuildContext context, WidgetRef ref) {
    final problem = findHomeworkProblem(
      ref.read(homeworkDraftProvider(assignmentId)),
    );
    if (problem != null) {
      ScaffoldMessenger.of(context).showMessage(problem);
    } else {
      context.push('/student/assignments/$assignmentId/submit/preview');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: PendingAssignmentView(
          assignmentId: assignmentId,
          header: AppScreenHeader(
            title: t('Submission'),
            onBack: () => context.pop(),
          ),
          child: AppButtonPage(
            button: AppWideButton(
              label: t('Continue'),
              onPressed: () => _continue(context, ref),
            ),
            children: [
              HomeworkAnswerField(assignmentId: assignmentId),
              const SizedBox(height: 32),
              PhotoUploadBox(draftId: assignmentId),
              const SizedBox(height: 32),
              PdfUploadBox(draftId: assignmentId),
            ],
          ),
        ),
      ),
    );
  }
}
