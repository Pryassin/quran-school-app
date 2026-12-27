import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_async_screen.dart';
import '../../../core/widgets/app_message_page.dart';
import '../../../core/widgets/app_refresh_indicator.dart';
import '../../../core/widgets/app_screen_header.dart';
import '../../../core/widgets/app_state_message.dart';
import '../../../shared/models/school_class.dart';
import '../../auth/providers/session_provider.dart';
import '../providers/student_school_provider.dart';
import 'widgets/green_header_page.dart';
import 'widgets/group_skeleton.dart';
import 'widgets/school_images.dart';
import 'widgets/teacher_tile.dart';

/// My Groups, from the Figma section "Group". The design shows one group; any
/// others follow below it.
class StudentGroupScreen extends ConsumerWidget {
  static const _title = 'My Groups';

  const StudentGroupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void goBack() => context.go('/student');

    return AppAsyncScreen(
      value: ref.watch(studentClassesProvider),
      title: _title,
      onBack: goBack,
      skeleton: const GroupSkeleton(),
      errorMessage: 'Your groups could not be loaded',
      onRetry: () => ref.invalidate(studentClassesProvider),
      hasHeader: (groups) => groups.isEmpty,
      builder: (groups) {
        Future<void> refresh() => ref.refresh(studentClassesProvider.future);

        if (groups.isEmpty) {
          return AppRefreshIndicator(
            onRefresh: refresh,
            // Not in Figma.
            child: const AppMessagePage(
              message: AppStateMessage(
                imagePath: 'assets/images/state_no_homework.png',
                imageSize: Size(267.47, 212.86),
                title: 'No group yet',
                message: 'You were not added to a group yet',
              ),
            ),
          );
        }
        final session = ref.watch(sessionProvider).value;
        return GreenHeaderPage(
          background: AppColors.panelBg,
          onRefresh: refresh,
          children: [
            _GroupHeader(title: _title, onBack: goBack),
            _GroupList(groups: groups, studentName: session?.fullName ?? ''),
          ],
        );
      },
    );
  }
}

/// Green header with a 120 px photo, half over the gray panel below it.
class _GroupHeader extends StatelessWidget {
  static const _photoSize = 120.0;

  final String title;
  final VoidCallback onBack;

  const _GroupHeader({required this.title, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.selectedBg,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            top: -44,
            left: 0,
            right: 0,
            child: SvgPicture.asset(
              'assets/images/login_pattern.svg',
              excludeFromSemantics: true,
            ),
          ),
          Container(
            height: _photoSize / 2 + 1,
            decoration: const BoxDecoration(
              color: AppColors.panelBg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
          ),
          Column(
            children: [
              AppScreenHeader(title: title, onBack: onBack),
              const SizedBox(height: 16),
              Container(
                width: _photoSize,
                height: _photoSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.heroCardBorder),
                  image: const DecorationImage(
                    image: groupImage,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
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
              Text('Student name:', style: label),
              const SizedBox(height: 4),
              Text(studentName, style: AppTypography.answerTitle),
            ],
            const SizedBox(height: 40),
            Text('Teachers:', style: label),
            for (final course in group.courses)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: TeacherTile(
                  name: course.teacherName,
                  subject: course.subjectName,
                ),
              ),
          ],
        ],
      ),
    );
  }
}
