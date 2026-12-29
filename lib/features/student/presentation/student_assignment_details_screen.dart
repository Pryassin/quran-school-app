import 'package:flutter/widgets.dart';

import '../../../core/l10n/app_language.dart';
import '../../../shared/screens/assignment_details_screen.dart';
import '../providers/student_assignments_provider.dart';

/// One assignment of the student, with a button to send the homework.
class StudentAssignmentDetailsScreen extends StatelessWidget {
  final String assignmentId;

  const StudentAssignmentDetailsScreen({super.key, required this.assignmentId});

  @override
  Widget build(BuildContext context) => AssignmentDetailsScreen(
    provider: studentAssignmentsProvider,
    assignmentId: assignmentId,
    errorMessage: t('Your assignments could not be loaded'),
    homeworkTitle: t('Your homework:'),
    listPath: '/student/assignments',
    canSubmit: true,
  );
}
