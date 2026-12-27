import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/app_state_message.dart';
import '../../../../shared/models/assignment_model.dart';
import '../../providers/student_assignments_provider.dart';
import 'assignments_load_error.dart';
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
            AsyncValue(value: final items?) =>
              _canSubmit(items) ? child : const _NotAvailable(),
            _ => AssignmentsLoadError(
              onRetry: () => ref.invalidate(studentAssignmentsProvider),
            ),
          },
        ),
      ],
    );
  }

  bool _canSubmit(List<StudentAssignment> items) => items.any(
    (item) =>
        item.id == assignmentId && item.status == AssignmentStatus.pending,
  );
}

class _NotAvailable extends StatelessWidget {
  const _NotAvailable();

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      padding: EdgeInsets.only(top: 96, bottom: 24),
      child: AppStateMessage(
        imagePath: 'assets/images/state_no_homework.png',
        imageSize: Size(267.47, 212.86),
        title: 'Nothing to submit',
        message: 'This homework was already sent or removed',
      ),
    );
  }
}
