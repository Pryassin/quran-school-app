import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/app_async_screen.dart';
import '../../../core/widgets/app_filter_chips.dart';
import '../../../core/widgets/app_message_page.dart';
import '../../../core/widgets/app_refresh_indicator.dart';
import '../../../core/widgets/app_segmented_switch.dart';
import '../../../core/widgets/app_state_message.dart';
import '../../../shared/models/student_homework.dart';
import '../providers/teacher_homework_provider.dart';
import 'widgets/homework_card.dart';
import 'widgets/homework_list_skeleton.dart';

/// What the students of a group sent, from the Figma section "HomeWork".
class TeacherHomeworkListScreen extends ConsumerWidget {
  final String groupId;

  const TeacherHomeworkListScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = groupHomeworkProvider(groupId);
    return AppAsyncScreen(
      value: ref.watch(provider),
      title: t('My Homeworks'),
      onBack: () => context.go('/teacher/homework'),
      skeleton: const HomeworkListSkeleton(),
      errorMessage: t('The homeworks could not be loaded'),
      onRetry: () => ref.invalidate(provider),
      builder: (items) => _HomeworkList(
        items: items,
        onRefresh: () => ref.refresh(provider.future),
        onOpen: (item) => context.go('/teacher/homework/$groupId/${item.id}'),
      ),
    );
  }
}

class _HomeworkList extends StatefulWidget {
  final List<StudentHomework> items;
  final Future<void> Function() onRefresh;
  final ValueChanged<StudentHomework> onOpen;

  const _HomeworkList({
    required this.items,
    required this.onRefresh,
    required this.onOpen,
  });

  @override
  State<_HomeworkList> createState() => _HomeworkListState();
}

class _HomeworkListState extends State<_HomeworkList> {
  bool _showCorrected = false;
  late String? _month = _firstMonth();

  /// Opens on the newest homework that waits for a grade, or on this month.
  String _firstMonth() {
    for (final item in widget.items) {
      if (!item.isCorrected) return formatMonth(item.sentAt);
    }
    return formatMonth(DateTime.now());
  }

  /// Every month of this year so far, or since the oldest homework.
  List<String> _months() {
    final now = DateTime.now();
    var month = DateTime(now.year);
    for (final item in widget.items) {
      if (item.sentAt.isBefore(month)) {
        month = DateTime(item.sentAt.year, item.sentAt.month);
      }
    }
    return [
      for (; !month.isAfter(now); month = DateTime(month.year, month.month + 1))
        formatMonth(month),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final month = _month;
    final visible = [
      for (final item in widget.items)
        if (item.isCorrected == _showCorrected &&
            (month == null || formatMonth(item.sentAt) == month))
          item,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSegmentedSwitch(
          firstLabel: t('Pending'),
          secondLabel: t('Corrected'),
          isSecond: _showCorrected,
          onChanged: (value) => setState(() => _showCorrected = value),
        ),
        AppFilterChips(
          options: _months(),
          selected: month,
          onChanged: (value) => setState(() => _month = value),
        ),
        Expanded(
          child: AppRefreshIndicator(
            onRefresh: widget.onRefresh,
            child: visible.isEmpty
                ? AppMessagePage(
                    top: 56,
                    message: AppStateMessage(
                      imagePath: 'assets/images/state_no_homework.png',
                      imageSize: const Size(267.47, 212.86),
                      title: t('No homeworks yet'),
                      message: _showCorrected
                          ? t('There are no corrected homeworks here')
                          : t('There are no homeworks to correct here'),
                    ),
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 16),
                    itemBuilder: (_, index) => HomeworkCard(
                      homework: visible[index],
                      onOpen: () => widget.onOpen(visible[index]),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
