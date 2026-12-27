import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/screens/assignments_screen.dart';
import '../../../shared/widgets/assignments_skeleton.dart';
import '../providers/parent_provider.dart';
import 'widgets/selected_child_view.dart';

/// The assignments of the selected child.
class ParentAssignmentsScreen extends StatelessWidget {
  const ParentAssignmentsScreen({super.key});

  @override
  Widget build(BuildContext context) => SelectedChildView(
    title: 'Assignments',
    onBack: () => context.go('/parent'),
    skeleton: const AssignmentsSkeleton(),
    builder: (child) => AssignmentsScreen(
      provider: childAssignmentsProvider(child.id),
      title: "${child.firstName}'s Assignments",
      errorMessage: 'The assignments could not be loaded',
      homePath: '/parent',
      isForParent: true,
    ),
  );
}
