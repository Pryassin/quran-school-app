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
import '../providers/teacher_assignments_provider.dart';
import 'widgets/assignment_fields.dart';

/// Creates or changes an assignment, from the Figma frame "New Assignment".
class TeacherAssignmentFormScreen extends ConsumerWidget {
  final String draftId;

  const TeacherAssignmentFormScreen({super.key, required this.draftId});

  void _continue(BuildContext context, WidgetRef ref) {
    final problem = findAssignmentProblem(
      ref.read(homeworkDraftProvider(draftId)),
    );
    if (problem != null) {
      ScaffoldMessenger.of(context).showMessage(problem);
    } else {
      context.push('${assignmentFormPath(draftId)}/preview');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppScreenHeader(
              title: draftId == newAssignmentId
                  ? t('Create Assignments')
                  : t('Edit Assignment'),
              onBack: () => context.pop(),
            ),
            Expanded(
              child: AppButtonPage(
                button: AppWideButton(
                  label: t('Continue'),
                  onPressed: () => _continue(context, ref),
                ),
                children: [
                  AssignmentFields(draftId: draftId),
                  const SizedBox(height: 24),
                  Row(
                    spacing: 24,
                    children: [
                      Expanded(child: PdfUploadBox(draftId: draftId)),
                      Expanded(child: PhotoUploadBox(draftId: draftId)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
