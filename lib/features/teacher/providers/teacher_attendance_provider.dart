import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/models/group_attendance.dart';
import '../../../shared/models/teacher_group.dart';
import '../../auth/providers/session_list_provider.dart';
import '../data/teacher_attendance_repository.dart';

final teacherAttendanceRepositoryProvider = Provider(
  (ref) => TeacherAttendanceRepository(ref.watch(apiClientProvider)),
);

/// The days that were marked for a group, by the id of the group.
final groupAttendanceProvider = sessionListProviderFamily<GroupAttendance>(
  (ref, groupId) =>
      ref.watch(teacherAttendanceRepositoryProvider).getAttendance(groupId),
);

/// Saves the attendance of a day, then loads it again. Throws when it is not
/// saved. False when it is saved but could not be loaded again.
final markAttendanceProvider = Provider(
  (ref) => (TeacherGroup group, DateTime day, Set<String> absentIds) async {
    await ref
        .read(teacherAttendanceRepositoryProvider)
        .mark(group, day, absentIds);
    ref.invalidate(groupAttendanceProvider(group.id));
    try {
      await ref.read(groupAttendanceProvider(group.id).future);
      return true;
    } on DioException {
      return false;
    }
  },
);
