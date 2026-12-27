import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/models/attendance_model.dart';
import '../../auth/providers/session_provider.dart';
import '../data/student_attendance_repository.dart';

final studentAttendanceRepositoryProvider = Provider(
  (ref) => StudentAttendanceRepository(ref.watch(apiClientProvider)),
);

/// The classes the student missed, the newest first. Loaded again for each
/// login, and without automatic retries, like the assignments.
final studentAbsencesProvider = FutureProvider<List<AttendanceRecord>>((
  ref,
) async {
  if (ref.watch(sessionTokenProvider) == null) return const [];
  final records = await ref
      .watch(studentAttendanceRepositoryProvider)
      .getAttendance();
  return [
    for (final record in records)
      if (record.isAbsent) record,
  ];
}, retry: (_, _) => null);
