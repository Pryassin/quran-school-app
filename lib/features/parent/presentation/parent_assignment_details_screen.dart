import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../shared/screens/assignment_details_screen.dart';
import '../../../shared/widgets/assignment_details_skeleton.dart';
import '../providers/parent_provider.dart';
import 'widgets/selected_child_view.dart';

/// One assignment of the selected child. A parent can only read it.
class ParentAssignmentDetailsScreen extends StatelessWidget {
  final String assignmentId;

  const ParentAssignmentDetailsScreen({super.key, required this.assignmentId});

  @override
  Widget build(BuildContext context) => SelectedChildView(
    title: t('Assignment Details'),
    onBack: () => context.go('/parent/assignments'),
    skeleton: const AssignmentDetailsSkeleton(),
    builder: (child) => AssignmentDetailsScreen(
      provider: childAssignmentsProvider(child.id),
      assignmentId: assignmentId,
      errorMessage: t('The assignments could not be loaded'),
      homeworkTitle: t("{name}'s homework:", {'name': child.firstName}),
      listPath: '/parent/assignments',
    ),
  );
}
