import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Shows [child] in a sheet at the bottom of the screen, above the tabs. The
/// child closes it with `Navigator.pop`, and can pass what was chosen.
Future<T?> showAppSheet<T>(BuildContext context, Widget child) =>
    showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      backgroundColor: AppColors.background,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => child,
    );
