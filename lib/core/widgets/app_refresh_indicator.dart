import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Pull down to refresh. Says so when [onRefresh] fails; the content that was
/// already loaded stays.
class AppRefreshIndicator extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;

  const AppRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primaryGreen,
      onRefresh: () => _refresh(context),
      child: child,
    );
  }

  Future<void> _refresh(BuildContext context) async {
    try {
      await onRefresh();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Could not refresh. Try again.')),
        );
    }
  }
}
