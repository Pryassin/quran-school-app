import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/assignment_model.dart';
import '../../auth/providers/session_provider.dart';
import '../data/student_assignments_repository.dart';

/// Created again for each user, so nobody sees another student's work.
final studentAssignmentsRepositoryProvider = Provider((ref) {
  ref.watch(sessionProvider);
  return StudentAssignmentsRepository();
});

/// The student's assignments. Automatic retries are off because the screen
/// shows its own "Try again" action.
final studentAssignmentsProvider = FutureProvider<List<StudentAssignment>>(
  (ref) => ref.watch(studentAssignmentsRepositoryProvider).getAssignments(),
  retry: (_, _) => null,
);
