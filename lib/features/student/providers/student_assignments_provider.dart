import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/file_repository.dart';
import '../../../shared/models/homework_exception.dart';
import '../../../shared/providers/homework_draft_provider.dart';
import '../../auth/providers/session_list_provider.dart';
import '../data/student_assignments_repository.dart';

final studentAssignmentsRepositoryProvider = Provider(
  (ref) => StudentAssignmentsRepository(
    ref.watch(apiClientProvider),
    ref.watch(fileRepositoryProvider),
  ),
);

/// The student's assignments.
final studentAssignmentsProvider = sessionListProvider(
  (ref) => ref.watch(studentAssignmentsRepositoryProvider).getAssignments(),
);

/// Sends the homework of an assignment, then loads the assignments again so
/// this one shows as submitted. Throws a [HomeworkException] when it fails.
final submitHomeworkProvider = Provider(
  (ref) => (String assignmentId) async {
    final repository = ref.read(studentAssignmentsRepositoryProvider);
    try {
      await ref
          .read(homeworkDraftProvider(assignmentId).notifier)
          .submit(
            (draft, uploadedIds) =>
                repository.submitHomework(assignmentId, draft, uploadedIds),
          );
    } on HomeworkException catch (error) {
      // The assignment changed since it was loaded.
      if (error.failure == HomeworkFailure.alreadySent ||
          error.failure == HomeworkFailure.pastDue) {
        ref.invalidate(studentAssignmentsProvider);
      }
      rethrow;
    }
    ref.invalidate(studentAssignmentsProvider);
  },
);
