import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_async_screen.dart';
import '../../../core/widgets/app_message_page.dart';
import '../../../core/widgets/app_refresh_indicator.dart';
import '../../../core/widgets/app_state_message.dart';
import '../../../core/widgets/app_user_avatar.dart';
import '../../../shared/models/school_class.dart';
import '../../../shared/widgets/green_header_page.dart';
import '../../../shared/widgets/green_photo_header.dart';
import '../../../shared/widgets/group_skeleton.dart';
import '../../../shared/widgets/person_tile.dart';
import '../../../shared/widgets/school_images.dart';
import '../../auth/providers/session_provider.dart';
import '../providers/student_school_provider.dart';

/// My Groups, from the Figma section "Group". The design shows one group; any
/// others follow below it.
class StudentGroupScreen extends ConsumerWidget {
  static String get _title => t('My Groups');

  const StudentGroupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void goBack() => context.go('/student');

    return AppAsyncScreen(
      value: ref.watch(studentClassesProvider),
      title: _title,
      onBack: goBack,
      skeleton: const GroupSkeleton(),
      errorMessage: t('Your groups could not be loaded'),
      onRetry: () => ref.invalidate(studentClassesProvider),
      hasHeader: (groups) => groups.isEmpty,
      builder: (groups) {
        Future<void> refresh() => ref.refresh(studentClassesProvider.future);

        if (groups.isEmpty) {
          return AppRefreshIndicator(
            onRefresh: refresh,
            // Not in Figma.
            child: AppMessagePage(
              message: AppStateMessage(
                imagePath: 'assets/images/state_no_homework.png',
                imageSize: const Size(267.47, 212.86),
                title: t('No group yet'),
                message: t('You were not added to a group yet'),
              ),
            ),
          );
        }
        final session = ref.watch(sessionProvider).value;
        return GreenHeaderPage(
          background: AppColors.panelBg,
          onRefresh: refresh,
          children: [
            GreenPhotoHeader(
              title: _title,
              onBack: goBack,
              photo: const GroupPhoto(size: GreenPhotoHeader.photoSize),
            ),
            _GroupList(groups: groups, studentName: session?.fullName ?? ''),
          ],
        );
      },
    );
  }
}

class _GroupList extends StatelessWidget {
  final List<SchoolClass> groups;
  final String studentName;

  const _GroupList({required this.groups, required this.studentName});

  @override
  Widget build(BuildContext context) {
    final label = AppTypography.cardMeta.copyWith(color: AppColors.textMuted);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, group) in groups.indexed) ...[
            if (index > 0) const SizedBox(height: 40),
            Text(
              group.name,
              textAlign: TextAlign.center,
              style: AppTypography.heading.copyWith(
                color: AppColors.primaryGreen,
              ),
            ),
            if (index == 0) ...[
              const SizedBox(height: 40),
              Text(t('Student name:'), style: label),
              const SizedBox(height: 4),
              Text(studentName, style: AppTypography.answerTitle),
            ],
            const SizedBox(height: 40),
            Text(t('Teachers:'), style: label),
            for (final course in group.courses)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: PersonTile(
                  photo: AppUserAvatar(
                    name: course.teacherName,
                    photoId: course.teacherPhotoId,
                    size: 40,
                  ),
                  name: course.teacherName,
                  detail: course.subjectName,
                ),
              ),
          ],
        ],
      ),
    );
  }
}
