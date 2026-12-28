import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/widgets/app_state_message.dart';
import '../../../../shared/models/assignment_model.dart';
import '../../../../shared/widgets/assignments_load_error.dart';
import '../../providers/student_assignments_provider.dart';
import 'homework_submission_skeleton.dart';

/// Shows [child] only when homework can be sent for the assignment, and the
/// loading, error or "not available" state otherwise.
class PendingAssignmentView extends ConsumerWidget {
  final String assignmentId;
  final Widget header;
  final Widget child;

  const PendingAssignmentView({
    super.key,
    required this.assignmentId,
    required this.header,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assignments = ref.watch(studentAssignmentsProvider);
    if (!assignments.hasValue && assignments.isLoading) {
      return const HomeworkSubmissionSkeleton();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        Expanded(
          child: switch (assignments) {
            AsyncValue(value: final items?) => _content(items),
            _ => AssignmentsLoadError(
              error: assignments.error,
              onRetry: () => ref.invalidate(studentAssignmentsProvider),
            ),
          },
        ),
      ],
    );
  }

  Widget _content(List<StudentAssignment> items) {
    for (final item in items) {
      if (item.id != assignmentId) continue;
      if (item.canSubmit) return child;
      if (item.status == AssignmentStatus.pending) {
        return _NotAvailable(message: t('The deadline has passed'));
      }
    }
    return _NotAvailable(
      message: t('This homework was already sent or removed'),
    );
  }
}

class _NotAvailable extends StatelessWidget {
  final String message;

  const _NotAvailable({required this.message});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 96, bottom: 24),
      child: AppStateMessage(
        imagePath: 'assets/images/state_no_homework.png',
        imageSize: const Size(267.47, 212.86),
        title: t('Nothing to submit'),
        message: message,
      ),
    );
  }
}
