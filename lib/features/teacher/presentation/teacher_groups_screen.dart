import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_async_screen.dart';
import '../../../core/widgets/app_refresh_indicator.dart';
import '../../../core/widgets/app_user_avatar.dart';
import '../../../shared/models/teacher_group.dart';
import '../../../shared/widgets/green_header_page.dart';
import '../../../shared/widgets/green_photo_header.dart';
import '../../../shared/widgets/group_skeleton.dart';
import '../../../shared/widgets/person_tile.dart';
import '../../../shared/widgets/school_images.dart';
import '../../auth/providers/session_provider.dart';
import '../../profile/providers/profile_provider.dart';
import '../providers/teacher_school_provider.dart';
import 'widgets/no_groups_page.dart';

/// The modules and groups of the teacher, from the Figma section "Teacher
/// modules & groups".
class TeacherGroupsScreen extends ConsumerWidget {
  static String get _title => t('My Groups');

  const TeacherGroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void goBack() => context.go('/teacher');
    Future<void> refresh() => ref.refresh(teacherGroupsProvider.future);
    final name = ref.watch(sessionProvider).value?.fullName ?? '';

    return AppAsyncScreen(
      value: ref.watch(teacherGroupsProvider),
      title: _title,
      onBack: goBack,
      skeleton: const GroupSkeleton(),
      errorMessage: t('Your groups could not be loaded'),
      onRetry: () => ref.invalidate(teacherGroupsProvider),
      hasHeader: (groups) => groups.isEmpty,
      builder: (groups) => groups.isEmpty
          ? AppRefreshIndicator(onRefresh: refresh, child: const NoGroupsPage())
          : GreenHeaderPage(
              background: AppColors.panelBg,
              onRefresh: refresh,
              children: [
                GreenPhotoHeader(
                  title: _title,
                  onBack: goBack,
                  photo: AppUserAvatar(
                    name: name,
                    photoId: ref.watch(profileProvider).value?.photoId,
                    size: GreenPhotoHeader.photoSize,
                  ),
                ),
                _GroupsPanel(teacherName: name, groups: groups),
              ],
            ),
    );
  }
}

class _GroupsPanel extends StatelessWidget {
  final String teacherName;
  final List<TeacherGroup> groups;

  const _GroupsPanel({required this.teacherName, required this.groups});

  @override
  Widget build(BuildContext context) {
    final label = AppTypography.cardMeta.copyWith(color: AppColors.textMuted);
    final modules = {for (final group in groups) group.subjectName};
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            teacherName,
            textAlign: TextAlign.center,
            style: AppTypography.heading.copyWith(
              color: AppColors.primaryGreen,
            ),
          ),
          const SizedBox(height: 40),
          Text(t('Modules:'), style: label),
          const SizedBox(height: 4),
          for (final module in modules)
            Text(module, style: AppTypography.answerTitle),
          const SizedBox(height: 40),
          Text(t('Groups:'), style: label),
          for (final group in groups)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: PersonTile(
                photo: const GroupPhoto(),
                name: group.className,
                detail: group.subjectName,
              ),
            ),
        ],
      ),
    );
  }
}
