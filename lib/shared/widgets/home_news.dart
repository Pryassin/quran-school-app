import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_language.dart';
import '../../core/network/file_repository.dart';
import '../../core/widgets/app_inline_note.dart';
import '../../core/widgets/app_news_card.dart';
import '../../core/widgets/skeleton_bone.dart';
import '../models/news_item.dart';
import '../providers/news_provider.dart';

const _padding = EdgeInsets.symmetric(horizontal: 16);

/// Row of news on the Home tab. Scrolls past the right edge of the screen, as
/// in Figma.
class HomeNews extends ConsumerWidget {
  /// The news pages are below this path.
  final String homePath;

  const HomeNews({super.key, required this.homePath});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final news = ref.watch(newsProvider);
    return switch (news) {
      AsyncValue(value: final items?) when items.isEmpty => Padding(
        padding: _padding,
        child: AppInlineNote(t('There is no news at this moment')),
      ),
      AsyncValue(value: final items?) => _Row(
        children: [
          for (final item in items) _NewsCard(item: item, homePath: homePath),
        ],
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
          t('The news could not be loaded'),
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
  final String homePath;

  const _NewsCard({required this.item, required this.homePath});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imageId = item.imageId;
    return AppNewsCard(
      title: item.title,
      image: imageId == null ? null : ref.watch(fileImageProvider(imageId)),
      onTap: () => context.go('$homePath/news/${item.id}'),
    );
  }
}
