import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/models/assignment_model.dart';
import '../../auth/providers/session_provider.dart';
import '../data/student_assignments_repository.dart';

final studentAssignmentsRepositoryProvider = Provider(
  (ref) => StudentAssignmentsRepository(ref.watch(apiClientProvider)),
);

/// The student's assignments, loaded again for each login so nobody sees
/// another student's work. Automatic retries are off because the screen shows
/// its own "Try again" action.
final studentAssignmentsProvider = FutureProvider<List<StudentAssignment>>((
  ref,
) async {
  final token = ref.watch(
    sessionProvider.select((session) => session.value?.token),
  );
  if (token == null) return const [];
  return ref.watch(studentAssignmentsRepositoryProvider).getAssignments();
}, retry: (_, _) => null);

/// A sent file by its id. It is dropped from memory when no screen shows it.
final submittedFileProvider = FutureProvider.autoDispose
    .family<Uint8List, String>(
      (ref, id) => ref.watch(studentAssignmentsRepositoryProvider).getFile(id),
      retry: (_, _) => null,
    );
