import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/widgets/app_load_error.dart';
import '../../../../shared/widgets/photo_card.dart';
import '../../../../shared/widgets/school_images.dart';
import '../../providers/teacher_school_provider.dart';
import 'no_groups_page.dart';

/// List of the teacher's groups. Closes with the group that was tapped.
class GroupSheet extends ConsumerWidget {
  const GroupSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(teacherGroupsProvider);
    return switch (groups) {
      AsyncValue(value: []) => const NoGroupsPage(),
      AsyncValue(value: final items?) => ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, index) => PhotoCard(
          photo: const GroupPhoto(size: 52),
          title: items[index].className,
          detail: items[index].subjectName,
          onTap: () => Navigator.pop(context, items[index]),
        ),
      ),
      AsyncValue(isLoading: true) => const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator()),
      ),
      _ => AppLoadError(
        error: groups.error,
        message: t('Your groups could not be loaded'),
        onRetry: () => ref.invalidate(teacherGroupsProvider),
      ),
    };
  }
}
