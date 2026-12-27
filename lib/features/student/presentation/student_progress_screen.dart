import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/screens/progress_screen.dart';
import '../providers/student_assignments_provider.dart';

/// My progress.
class StudentProgressScreen extends StatelessWidget {
  const StudentProgressScreen({super.key});

  @override
  Widget build(BuildContext context) => ProgressScreen(
    provider: studentAssignmentsProvider,
    title: 'My progress',
    errorMessage: 'Your progress could not be loaded',
    emptyMessage: "you still didn't receive any grades from your teacher",
    onBack: () => context.go('/student'),
  );
}
