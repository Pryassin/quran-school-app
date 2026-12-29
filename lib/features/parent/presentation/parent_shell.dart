import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_tab_shell.dart';
import '../../../shared/providers/news_provider.dart';
import '../../agreements/presentation/agreement_gate.dart';
import '../providers/parent_provider.dart';

/// The tabs of the parent.
class ParentShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  /// Path of the page that is open.
  final String location;

  const ParentShell({
    super.key,
    required this.navigationShell,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    return AgreementGate(
      child: Consumer(
        // Nothing about the children is loaded before the parent answered.
        builder: (context, ref, _) => AppTabShell(
          navigationShell: navigationShell,
          isLoading: _isLoading(ref),
          // A page that was open may be about another child.
          resetsTabs: true,
        ),
      ),
    );
  }

  bool _isLoading(WidgetRef ref) {
    const isFirstLoad = AppTabShell.isFirstLoad;
    final page = location.split('/').elementAtOrNull(2);
    if (page == 'news') return isFirstLoad(ref, newsProvider);
    if (page != 'assignments' && page != 'progress' && page != 'attendance') {
      return false;
    }
    final child = ref.watch(selectedChildProvider).value;
    if (child == null) return isFirstLoad(ref, childrenProvider);
    return page == 'attendance'
        ? isFirstLoad(ref, childAttendanceProvider(child.id))
        : isFirstLoad(ref, childAssignmentsProvider(child.id));
  }
}
