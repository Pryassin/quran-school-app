import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_refresh_indicator.dart';

/// Page with a green top that scrolls with the content, so there is room for
/// it on small screens. Can be pulled down to refresh.
class GreenHeaderPage extends StatelessWidget {
  final Color background;
  final Future<void> Function() onRefresh;
  final List<Widget> children;

  const GreenHeaderPage({
    super.key,
    this.background = AppColors.background,
    required this.onRefresh,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      // Stays visible behind the status bar.
      color: AppColors.selectedBg,
      child: SafeArea(
        bottom: false,
        child: ColoredBox(
          color: background,
          child: AppRefreshIndicator(
            onRefresh: onRefresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 24),
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}
