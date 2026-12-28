import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/widgets/app_async_screen.dart';
import '../../../core/widgets/app_message_page.dart';
import '../../../core/widgets/app_refresh_indicator.dart';
import '../../../core/widgets/app_state_message.dart';
import '../../../shared/widgets/attendance_list.dart';
import '../../../shared/widgets/attendance_skeleton.dart';
import '../../../shared/widgets/attendance_totals.dart';
import '../providers/parent_provider.dart';
import 'widgets/selected_child_view.dart';

/// Every class the selected child followed or missed, with the totals.
class ParentAttendanceScreen extends ConsumerWidget {
  const ParentAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void goBack() => context.go('/parent');

    return SelectedChildView(
      title: t('Attendance'),
      onBack: goBack,
      skeleton: const AttendanceSkeleton(),
      builder: (child) {
        final provider = childAttendanceProvider(child.id);
        return AppAsyncScreen(
          value: ref.watch(provider),
          title: t("{name}'s Attendance", {'name': child.firstName}),
          onBack: goBack,
          skeleton: const AttendanceSkeleton(),
          errorMessage: t('The attendance could not be loaded'),
          onRetry: () => ref.invalidate(provider),
          builder: (records) => AppRefreshIndicator(
            onRefresh: () => ref.refresh(provider.future),
            child: records.isEmpty
                ? AppMessagePage(
                    message: AppStateMessage(
                      imagePath: 'assets/images/state_no_classes.png',
                      imageSize: const Size(180, 150),
                      title: t('No attendance yet'),
                      message: t('The classes of {name} will show here', {
                        'name': child.firstName,
                      }),
                    ),
                  )
                : AttendanceList(
                    records: records,
                    header: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      child: AttendanceTotals(
                        total: records.length,
                        absent: records.where((item) => item.isAbsent).length,
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }
}
