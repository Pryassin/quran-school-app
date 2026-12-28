import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Drawing of an empty or error screen. Some have a white background, which
/// gets round corners on a dark screen.
class AppPicture extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final BoxFit? fit;

  const AppPicture(this.path, {super.key, this.width, this.height, this.fit});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppColors.isDark ? 24 : 0),
    child: Image.asset(
      path,
      width: width,
      height: height,
      fit: fit,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    ),
  );
}
