import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/file_repository.dart';
import '../../../core/widgets/app_async_screen.dart';
import '../../../core/widgets/app_load_error.dart';
import '../providers/student_school_provider.dart';
import 'widgets/article_view.dart';

/// One piece of news, from the Figma section "News".
class StudentNewsScreen extends ConsumerWidget {
  final String newsId;

  const StudentNewsScreen({super.key, required this.newsId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void reload() => ref.invalidate(newsProvider);

    return AppAsyncScreen(
      value: ref.watch(newsProvider),
      title: 'News',
      onBack: () => context.go('/student'),
      skeleton: const ArticleSkeleton(label: 'Loading news'),
      errorMessage: 'The news could not be loaded',
      onRetry: reload,
      builder: (news) {
        final item = news.where((item) => item.id == newsId).firstOrNull;
        if (item == null) {
          return AppLoadError(
            error: null,
            message: 'This news is no longer available',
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
