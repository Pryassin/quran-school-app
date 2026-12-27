import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/models/assignment_model.dart';
import '../../../shared/models/attendance_model.dart';
import '../../../shared/models/child.dart';

/// Loads the children of the logged in parent, and how they do at school.
class ParentRepository {
  final Dio _client;

  const ParentRepository(this._client);

  Future<List<Child>> getChildren() =>
      _client.getList('parents/children', Child.fromJson);

  Future<List<StudentAssignment>> getAssignments(String childId) =>
      _client.getList(
        'parents/children/$childId/assignments',
        StudentAssignment.fromJson,
      );

  /// Every recorded class, the newest first.
  Future<List<AttendanceRecord>> getAttendance(String childId) =>
      _client.getList(
        'parents/children/$childId/attendance',
        AttendanceRecord.fromJson,
      );
}
