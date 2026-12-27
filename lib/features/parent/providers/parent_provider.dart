import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/models/assignment_model.dart';
import '../../../shared/models/attendance_model.dart';
import '../../../shared/models/child.dart';
import '../../auth/providers/session_list_provider.dart';
import '../../auth/providers/session_provider.dart';
import '../data/parent_repository.dart';

final parentRepositoryProvider = Provider(
  (ref) => ParentRepository(ref.watch(apiClientProvider)),
);

/// The children the school linked to the parent.
final childrenProvider = sessionListProvider<Child>(
  (ref) => ref.watch(parentRepositoryProvider).getChildren(),
);

/// The assignments of the child with this id.
final childAssignmentsProvider = sessionListProviderFamily<StudentAssignment>(
  (ref, childId) => ref.watch(parentRepositoryProvider).getAssignments(childId),
);

/// The attendance of the child with this id, the newest class first.
final childAttendanceProvider = sessionListProviderFamily<AttendanceRecord>(
  (ref, childId) => ref.watch(parentRepositoryProvider).getAttendance(childId),
);

/// The id of the child the parent chose on Home. Null until they choose, and
/// again after each login.
final chosenChildIdProvider = NotifierProvider<ChosenChildId, String?>(
  ChosenChildId.new,
);

class ChosenChildId extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(sessionTokenProvider);
    return null;
  }

  void choose(String id) => state = id;
}

/// The child that every tab is about: the chosen one, or else the first. Null
/// when the parent has no children.
final selectedChildProvider = Provider<AsyncValue<Child?>>((ref) {
  final chosenId = ref.watch(chosenChildIdProvider);
  return ref
      .watch(childrenProvider)
      .whenData(
        (children) =>
            children.where((child) => child.id == chosenId).firstOrNull ??
            children.firstOrNull,
      );
});
