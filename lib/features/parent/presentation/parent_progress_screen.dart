import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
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
      title: t('Progress'),
      onBack: goBack,
      skeleton: const ProgressSkeleton(),
      builder: (child) => ProgressScreen(
        provider: childAssignmentsProvider(child.id),
        title: t("{name}'s progress", {'name': child.firstName}),
        errorMessage: t('The progress could not be loaded'),
        emptyMessage: t("{name} didn't receive any grades yet", {
          'name': child.firstName,
        }),
        onBack: goBack,
        studentName: child.firstName,
      ),
    );
  }
}
