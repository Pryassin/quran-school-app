import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_language.dart';
import '../../core/network/file_repository.dart';
import '../../core/widgets/app_async_screen.dart';
import '../../core/widgets/app_load_error.dart';
import '../providers/news_provider.dart';
import '../widgets/article_view.dart';

/// One piece of news, from the Figma section "News".
class NewsScreen extends ConsumerWidget {
  final String newsId;
  final VoidCallback onBack;

  const NewsScreen({super.key, required this.newsId, required this.onBack});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void reload() => ref.invalidate(newsProvider);

    return AppAsyncScreen(
      value: ref.watch(newsProvider),
      title: t('News'),
      onBack: onBack,
      skeleton: ArticleSkeleton(label: t('Loading news')),
      errorMessage: t('The news could not be loaded'),
      onRetry: reload,
      builder: (news) {
        final item = news.where((item) => item.id == newsId).firstOrNull;
        if (item == null) {
          return AppLoadError(
            error: null,
            message: t('This news is no longer available'),
            onRetry: reload,
          );
        }
        final imageId = item.imageId;
        return ArticleView(
          hasImage: imageId != null,
          image: imageId == null ? null : ref.watch(fileImageProvider(imageId)),
          title: item.title,
          text: item.content,
        );
      },
    );
  }
}
