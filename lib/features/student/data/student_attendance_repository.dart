import 'package:dio/dio.dart';

import '../../../shared/models/attendance_model.dart';

/// Loads the attendance of the logged in student.
class StudentAttendanceRepository {
  final Dio _client;

  const StudentAttendanceRepository(this._client);

  /// Every recorded class, the newest first.
  Future<List<AttendanceRecord>> getAttendance() async {
    final response = await _client.get<List<dynamic>>('attendance/my');
    return [
      for (final item in response.data!)
        AttendanceRecord.fromJson(item as Map<String, dynamic>),
    ];
  }
}
