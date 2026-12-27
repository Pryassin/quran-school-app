import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/assignment_model.dart';
import '../data/student_assignments_repository.dart';

final studentAssignmentsRepositoryProvider = Provider(
  (ref) => StudentAssignmentsRepository(),
);

/// The student's assignments. Automatic retries are off because the screen
/// shows its own "Try again" action.
final studentAssignmentsProvider = FutureProvider<List<StudentAssignment>>(
  (ref) => ref.watch(studentAssignmentsRepositoryProvider).getAssignments(),
  retry: (_, _) => null,
);
