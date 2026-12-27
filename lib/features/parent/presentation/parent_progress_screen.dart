import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/screens/progress_screen.dart';
import '../../../shared/widgets/progress_skeleton.dart';
import '../providers/parent_provider.dart';
import 'widgets/selected_child_view.dart';

/// The grades of the selected child.
class ParentProgressScreen extends StatelessWidget {
  const ParentProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void goBack() => context.go('/parent');

    return SelectedChildView(
      title: 'Progress',
      onBack: goBack,
      skeleton: const ProgressSkeleton(),
      builder: (child) => ProgressScreen(
        provider: childAssignmentsProvider(child.id),
        title: "${child.firstName}'s progress",
        errorMessage: 'The progress could not be loaded',
        emptyMessage: "${child.firstName} didn't receive any grades yet",
        onBack: goBack,
        studentName: child.firstName,
      ),
    );
  }
}
