import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/models/student_homework.dart';

/// Loads and grades what the students sent.
class TeacherHomeworkRepository {
  final Dio _client;

  const TeacherHomeworkRepository(this._client);

  /// For every assignment of the group, the newest first.
  Future<List<StudentHomework>> getHomework(String groupId) =>
      _client.getList('submissions/group/$groupId', StudentHomework.fromJson);

  /// Replaces the grade when there is one already.
  Future<void> grade(
    String homeworkId, {
    required double grade,
    required String remarks,
  }) => _client.post<dynamic>(
    'submissions/$homeworkId/grade',
    data: {'grade': grade, 'remarks': remarks.isEmpty ? null : remarks},
  );
}
