import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/models/teacher_group.dart';

/// Loads what the school set up for the logged in teacher.
class TeacherSchoolRepository {
  final Dio _client;

  const TeacherSchoolRepository(this._client);

  /// By class and subject name.
  Future<List<TeacherGroup>> getGroups() =>
      _client.getList('allocations/my', TeacherGroup.fromJson);
}
