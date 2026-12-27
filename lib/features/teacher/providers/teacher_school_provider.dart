import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/models/teacher_group.dart';
import '../../auth/providers/session_list_provider.dart';
import '../data/teacher_school_repository.dart';

final teacherSchoolRepositoryProvider = Provider(
  (ref) => TeacherSchoolRepository(ref.watch(apiClientProvider)),
);

/// The groups of the teacher, with their students.
final teacherGroupsProvider = sessionListProvider<TeacherGroup>(
  (ref) => ref.watch(teacherSchoolRepositoryProvider).getGroups(),
);
