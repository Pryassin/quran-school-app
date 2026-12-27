import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/file_repository.dart';
import '../../../../core/widgets/app_inline_note.dart';
import '../../../../core/widgets/app_news_card.dart';
import '../../../../core/widgets/skeleton_bone.dart';
import '../../../../shared/models/news_item.dart';
import '../../providers/student_school_provider.dart';

const _padding = EdgeInsets.symmetric(horizontal: 16);

/// Row of news on the Home tab. Scrolls past the right edge of the screen, as
/// in Figma.
class HomeNews extends ConsumerWidget {
  const HomeNews({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final news = ref.watch(newsProvider);
    return switch (news) {
      AsyncValue(value: final items?) when items.isEmpty => const Padding(
        padding: _padding,
        child: AppInlineNote('There is no news at this moment'),
      ),
      AsyncValue(value: final items?) => _Row(
        children: [for (final item in items) _NewsCard(item: item)],
      ),
      AsyncValue(isLoading: true) => const _Row(
        children: [
          SkeletonBone(width: AppNewsCard.width, height: 96),
          SkeletonBone(width: AppNewsCard.width, height: 96),
        ],
      ),
      _ => Padding(
        padding: _padding,
        child: AppInlineNote(
          'The news could not be loaded',
          onRetry: () => ref.invalidate(newsProvider),
        ),
      ),
    };
  }
}

class _Row extends StatelessWidget {
  final List<Widget> children;

  const _Row({required this.children});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: _padding,
      child: Row(
        spacing: 24,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _NewsCard extends ConsumerWidget {
  final NewsItem item;

  const _NewsCard({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imageId = item.imageId;
    return AppNewsCard(
      title: item.title,
      image: imageId == null ? null : ref.watch(fileImageProvider(imageId)),
      onTap: () => context.go('/student/news/${item.id}'),
    );
  }
}
