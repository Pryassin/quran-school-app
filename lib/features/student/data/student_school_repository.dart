import 'package:dio/dio.dart';

import '../../../shared/models/lesson.dart';
import '../../../shared/models/news_item.dart';
import '../../../shared/models/school_class.dart';

/// Loads what the school set up for the logged in student.
class StudentSchoolRepository {
  final Dio _client;

  const StudentSchoolRepository(this._client);

  Future<List<SchoolClass>> getClasses() =>
      _getList('classes/my', SchoolClass.fromJson);

  /// The lessons of a week, by day and time.
  Future<List<Lesson>> getLessons() => _getList('lessons/my', Lesson.fromJson);

  /// The newest first.
  Future<List<NewsItem>> getNews() => _getList('news', NewsItem.fromJson);

  Future<List<T>> _getList<T>(
    String path,
    T Function(Map<String, dynamic> json) fromJson,
  ) async {
    final response = await _client.get<List<dynamic>>(path);
    return [
      for (final item in response.data!) fromJson(item as Map<String, dynamic>),
    ];
  }
}
