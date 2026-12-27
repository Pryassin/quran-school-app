import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/models/lesson.dart';
import '../../../shared/models/news_item.dart';
import '../../../shared/models/school_class.dart';
import '../../auth/providers/session_provider.dart';
import '../data/student_school_repository.dart';

final studentSchoolRepositoryProvider = Provider(
  (ref) => StudentSchoolRepository(ref.watch(apiClientProvider)),
);

/// The classes of the student, with their courses and teachers.
final studentClassesProvider = _listProvider<SchoolClass>(
  (school) => school.getClasses(),
);

/// The student's lessons of every week, by day and time.
final studentLessonsProvider = _listProvider<Lesson>(
  (school) => school.getLessons(),
);

/// The news of the school, the newest first.
final newsProvider = _listProvider<NewsItem>((school) => school.getNews());

/// Loaded again for each login, and without automatic retries, like the
/// assignments.
FutureProvider<List<T>> _listProvider<T>(
  Future<List<T>> Function(StudentSchoolRepository school) load,
) => FutureProvider<List<T>>((ref) async {
  if (ref.watch(sessionTokenProvider) == null) return const [];
  return load(ref.watch(studentSchoolRepositoryProvider));
}, retry: (_, _) => null);
