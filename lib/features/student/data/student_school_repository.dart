import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/models/news_item.dart';
import '../../../shared/models/school_class.dart';

/// Loads what the school set up for the logged in student.
class StudentSchoolRepository {
  final Dio _client;

  const StudentSchoolRepository(this._client);

  Future<List<SchoolClass>> getClasses() =>
      _client.getList('classes/my', SchoolClass.fromJson);

  /// The newest first.
  Future<List<NewsItem>> getNews() =>
      _client.getList('news', NewsItem.fromJson);
}
