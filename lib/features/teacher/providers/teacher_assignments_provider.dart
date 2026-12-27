import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/file_repository.dart';
import '../../../shared/providers/homework_draft_provider.dart';
import '../../auth/providers/session_list_provider.dart';
import '../data/teacher_assignments_repository.dart';
import 'teacher_homework_provider.dart';
import 'teacher_school_provider.dart';

/// The id of the draft of a new assignment. Other drafts have the id of the
/// assignment that they change.
const newAssignmentId = 'new';

final teacherAssignmentsRepositoryProvider = Provider(
  (ref) => TeacherAssignmentsRepository(
    ref.watch(apiClientProvider),
    ref.watch(fileRepositoryProvider),
  ),
);

/// What the teacher gave to all groups, the newest first.
final teacherAssignmentsProvider = sessionListProvider(
  (ref) => ref.watch(teacherAssignmentsRepositoryProvider).getAssignments(),
);

/// Sends the draft with this id. Throws a [HomeworkException] when it fails.
final saveAssignmentProvider = Provider(
  (ref) => (String draftId) async {
    final repository = ref.read(teacherAssignmentsRepositoryProvider);
    final id = draftId == newAssignmentId ? null : draftId;
    await ref
        .read(homeworkDraftProvider(draftId).notifier)
        .submit(
          (draft, uploadedIds) => repository.save(id, draft, uploadedIds),
        );
    _loadAgain(ref);
  },
);

/// Also removes what the students sent for it. Throws when it fails.
final deleteAssignmentProvider = Provider(
  (ref) => (String id) async {
    await ref.read(teacherAssignmentsRepositoryProvider).delete(id);
    _loadAgain(ref);
  },
);

/// The homework of the students shows the title of the assignment, and the
/// groups count it.
void _loadAgain(Ref ref) {
  ref.invalidate(teacherAssignmentsProvider);
  ref.invalidate(groupHomeworkProvider);
  ref.invalidate(teacherGroupsProvider);
}
