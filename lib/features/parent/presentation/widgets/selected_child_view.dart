import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/widgets/app_async_screen.dart';
import '../../../../core/widgets/app_message_page.dart';
import '../../../../core/widgets/app_refresh_indicator.dart';
import '../../../../shared/models/child.dart';
import '../../providers/parent_provider.dart';
import 'no_children_message.dart';

/// A screen about the selected child. Shows [skeleton] until the children are
/// loaded, and a message when there are none.
class SelectedChildView extends ConsumerWidget {
  /// Shown without a child.
  final String title;
  final VoidCallback onBack;
  final Widget skeleton;
  final Widget Function(Child child) builder;

  const SelectedChildView({
    super.key,
    required this.title,
    required this.onBack,
    required this.skeleton,
    required this.builder,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppAsyncScreen(
      value: ref.watch(selectedChildProvider),
      title: title,
      onBack: onBack,
      skeleton: skeleton,
      errorMessage: t('Your children could not be loaded'),
      onRetry: () => ref.invalidate(childrenProvider),
      hasHeader: (child) => child == null,
      builder: (child) => child == null
          ? AppRefreshIndicator(
              onRefresh: () => ref.refresh(childrenProvider.future),
              child: AppMessagePage(message: NoChildrenMessage()),
            )
          // Starts again for another child, without the filters of this one.
          : KeyedSubtree(key: ValueKey(child.id), child: builder(child)),
    );
  }
}
