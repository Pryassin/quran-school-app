import '../../core/network/api_client.dart';
import '../../features/auth/providers/session_list_provider.dart';
import '../models/lesson.dart';

/// The weekly lessons a student follows or a teacher gives, by day and time.
final lessonsProvider = sessionListProvider<Lesson>(
  (ref) => ref.watch(apiClientProvider).getList('lessons/my', Lesson.fromJson),
);
