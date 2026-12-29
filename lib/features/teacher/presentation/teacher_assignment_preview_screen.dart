import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/screens/homework_preview_screen.dart';
import '../providers/teacher_assignments_provider.dart';
import 'widgets/assignment_fields.dart';

/// Last check before the teacher sends an assignment to the group.
class TeacherAssignmentPreviewScreen extends ConsumerWidget {
  final String draftId;

  const TeacherAssignmentPreviewScreen({super.key, required this.draftId});

  @override
  Widget build(BuildContext context, WidgetRef ref) => HomeworkPreviewScreen(
    draftId: draftId,
    fields: AssignmentFields(draftId: draftId),
    findProblem: findAssignmentProblem,
    onSubmit: () => ref.read(saveAssignmentProvider)(draftId),
    onSent: () => context.go('/teacher/assignment-sent'),
  );
}
