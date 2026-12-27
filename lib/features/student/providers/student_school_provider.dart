import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/models/news_item.dart';
import '../../../shared/models/school_class.dart';
import '../../auth/providers/session_list_provider.dart';
import '../data/student_school_repository.dart';

final studentSchoolRepositoryProvider = Provider(
  (ref) => StudentSchoolRepository(ref.watch(apiClientProvider)),
);

/// The classes of the student, with their courses and teachers.
final studentClassesProvider = sessionListProvider<SchoolClass>(
  (ref) => ref.watch(studentSchoolRepositoryProvider).getClasses(),
);

/// The news of the school, the newest first.
final newsProvider = sessionListProvider<NewsItem>(
  (ref) => ref.watch(studentSchoolRepositoryProvider).getNews(),
);
