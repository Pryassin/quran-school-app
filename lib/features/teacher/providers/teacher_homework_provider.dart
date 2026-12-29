import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/models/student_homework.dart';
import '../../auth/providers/session_list_provider.dart';
import '../data/teacher_homework_repository.dart';
import 'teacher_school_provider.dart';

final teacherHomeworkRepositoryProvider = Provider(
  (ref) => TeacherHomeworkRepository(ref.watch(apiClientProvider)),
);

/// What the students of a group sent, by the id of the group.
final groupHomeworkProvider = sessionListProviderFamily<StudentHomework>(
  (ref, groupId) =>
      ref.watch(teacherHomeworkRepositoryProvider).getHomework(groupId),
);

/// Saves a grade, then loads what changed again. Throws when it fails.
final gradeHomeworkProvider = Provider(
  (ref) =>
      (
        String groupId,
        String homeworkId, {
        required double grade,
        required String remarks,
      }) async {
        await ref
            .read(teacherHomeworkRepositoryProvider)
            .grade(homeworkId, grade: grade, remarks: remarks);
        ref.invalidate(groupHomeworkProvider(groupId));
        // It counts the homework without a grade.
        ref.invalidate(teacherGroupsProvider);
      },
);
