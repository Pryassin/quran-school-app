import 'package:flutter/widgets.dart';

import '../../../shared/screens/assignments_screen.dart';
import '../providers/student_assignments_provider.dart';

/// My Assignments.
class StudentAssignmentsScreen extends StatelessWidget {
  const StudentAssignmentsScreen({super.key});

  @override
  Widget build(BuildContext context) => AssignmentsScreen(
    provider: studentAssignmentsProvider,
    title: 'My Assignments',
    errorMessage: 'Your assignments could not be loaded',
    homePath: '/student',
  );
}
