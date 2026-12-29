import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/utils/date_format.dart';
import '../../../shared/models/attendance_model.dart';
import '../../../shared/models/group_attendance.dart';
import '../../../shared/models/teacher_group.dart';

class TeacherAttendanceRepository {
  final Dio _client;

  const TeacherAttendanceRepository(this._client);

  /// Every day that was marked, the last one first.
  Future<List<GroupAttendance>> getAttendance(String groupId) =>
      _client.getList('attendance/group/$groupId', GroupAttendance.fromJson);

  /// Marks the students in [absentIds] as absent and the others as present.
  /// Replaces what was marked for this day before.
  Future<void> mark(TeacherGroup group, DateTime day, Set<String> absentIds) =>
      _client.post<dynamic>(
        'attendance/mark',
        data: {
          'allocationId': group.id,
          'date': formatApiDate(day),
          'records': [
            for (final student in group.students)
              {
                'studentId': student.id,
                'status':
                    (absentIds.contains(student.id)
                            ? AttendanceStatus.absent
                            : AttendanceStatus.present)
                        .index,
              },
          ],
        },
      );
}
