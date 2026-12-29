import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_user_avatar.dart';
import '../../../shared/screens/schedule_screen.dart';
import '../../../shared/widgets/day_lessons_card.dart';
import '../../auth/providers/session_provider.dart';
import '../../profile/providers/profile_provider.dart';

/// The teacher's lessons, in one card with the groups.
class TeacherScheduleScreen extends ConsumerWidget {
  const TeacherScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(sessionProvider).value?.fullName ?? '';
    final photoId = ref.watch(profileProvider).value?.photoId;
    return ScheduleScreen(
      onBack: () => context.go('/teacher'),
      cardsBuilder: (lessons, weekday) => [
        DayLessonsCard(
          title: name,
          photo: AppUserAvatar(name: name, photoId: photoId, size: 40),
          lessons: [
            for (final lesson in lessons)
              if (lesson.weekday == weekday) lesson,
          ],
          showGroups: true,
        ),
      ],
    );
  }
}
