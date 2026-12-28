import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_language.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_action_tile.dart';
import '../../../core/widgets/app_brand_header.dart';
import '../../../core/widgets/app_feature_banner.dart';
import '../../../core/widgets/app_filter_chips.dart';
import '../../../core/widgets/app_inline_note.dart';
import '../../../core/widgets/app_refresh_indicator.dart';
import '../../../core/widgets/app_section_header.dart';
import '../../../core/widgets/skeleton_bone.dart';
import '../../../shared/models/child.dart';
import '../../../shared/providers/news_provider.dart';
import '../../../shared/widgets/home_news.dart';
import '../providers/parent_provider.dart';
import 'widgets/no_children_message.dart';

const _padding = EdgeInsets.symmetric(horizontal: 16);

/// Home of a parent. The child chosen here is the one of every tab.
class ParentHomeScreen extends ConsumerWidget {
  const ParentHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(selectedChildProvider);

    return Scaffold(
      body: SafeArea(
        child: AppRefreshIndicator(
          onRefresh: () => Future.wait([
            ref.refresh(newsProvider.future),
            ref.refresh(childrenProvider.future),
            if (child.value case final child?)
              ref.refresh(childAssignmentsProvider(child.id).future),
          ]),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(padding: _padding, child: AppBrandHeader()),
                const SizedBox(height: 24),
                switch (child) {
                  AsyncValue(value: final child?) => _ChildSection(
                    child: child,
                  ),
                  AsyncValue(hasValue: true) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: NoChildrenMessage(),
                  ),
                  AsyncValue(isLoading: true) => const _ChildSkeleton(),
                  _ => Padding(
                    padding: _padding,
                    child: AppInlineNote(
                      t('Your children could not be loaded'),
                      onRetry: () => ref.invalidate(childrenProvider),
                    ),
                  ),
                },
                const SizedBox(height: 24),
                Padding(
                  padding: _padding,
                  child: AppSectionHeader(title: t('News')),
                ),
                const SizedBox(height: 16),
                const HomeNews(homePath: '/parent'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The choice of a child, with the homework and pages of [child].
class _ChildSection extends ConsumerWidget {
  final Child child;

  const _ChildSection({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final names = Child.shortNames(ref.watch(childrenProvider).value ?? []);
    final name = child.firstName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (names.length > 1) ...[
          Padding(
            padding: _padding,
            child: AppSectionHeader(title: t('My Children')),
          ),
          AppFilterChips(
            options: names.values.toList(),
            selected: names[child],
            onChanged: (selected) {
              // Null for the child that is already selected.
              for (final MapEntry(key: child, value: name) in names.entries) {
                if (name == selected) {
                  ref.read(chosenChildIdProvider.notifier).choose(child.id);
                }
              }
            },
          ),
        ],
        Padding(
          padding: _padding,
          child: Column(
            children: [
              _HomeworkBanner(child: child),
              const SizedBox(height: 16),
              SizedBox(
                height: AppActionTile.heightOf(context),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 23,
                  children: [
                    Expanded(
                      child: AppActionTile(
                        title: t("{name}'s\nProgress", {'name': name}),
                        backgroundColor: AppColors.cardCoral,
                        assetPath: 'assets/images/tile_progress.png',
                        iconWidth: 81,
                        iconHeight: 76,
                        iconTop: 18,
                        onTap: () => context.go('/parent/progress'),
                      ),
                    ),
                    Expanded(
                      child: AppActionTile(
                        title: t("{name}'s\nAttendance", {'name': name}),
                        backgroundColor: AppColors.cardPurple,
                        assetPath: 'assets/images/tile_attendance.png',
                        iconWidth: 74,
                        iconHeight: 76,
                        iconTop: 19,
                        onTap: () => context.go('/parent/attendance'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// How many homeworks [child] can still send.
class _HomeworkBanner extends ConsumerWidget {
  final Child child;

  const _HomeworkBanner({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final left = ref
        .watch(childAssignmentsProvider(child.id))
        .value
        ?.where((item) => item.canSubmit)
        .length;
    final name = child.firstName;
    final (title, subtitle) = switch (left) {
      // Not loaded. The Assignments tab explains any problem.
      null => (
        t('See the *Homework*'),
        t('Follow the homework of {name}', {'name': name}),
      ),
      0 => (
        t('No *Homework* left'),
        t('{name} has no homework to send', {'name': name}),
      ),
      1 => (
        t('1 *Homework* left'),
        t('{name} still has 1 homework to send', {'name': name}),
      ),
      _ => (
        t('{count} *Homework* left', {'count': left}),
        t('{name} still has {count} homeworks to send', {
          'name': name,
          'count': left,
        }),
      ),
    };

    return AppFeatureBanner(
      label: child.fullName,
      title: title,
      subtitle: subtitle,
      textWidth: 180,
      imagePath: 'assets/images/banner_enrollments.jpg',
      actionLabel: t('Check Now'),
      onAction: () => context.go('/parent/assignments'),
    );
  }
}

class _ChildSkeleton extends StatelessWidget {
  const _ChildSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: t('Loading your children'),
      child: const Padding(
        padding: _padding,
        child: Column(
          spacing: 16,
          children: [
            SkeletonBone(width: double.infinity, height: 140, radius: 22),
            Row(
              spacing: 23,
              children: [
                Expanded(
                  child: SkeletonBone(
                    width: double.infinity,
                    height: 140,
                    radius: 24,
                  ),
                ),
                Expanded(
                  child: SkeletonBone(
                    width: double.infinity,
                    height: 140,
                    radius: 24,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
