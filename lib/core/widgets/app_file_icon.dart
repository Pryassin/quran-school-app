import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';

/// Icon of a PDF or image file: "file_pdf" or "file_image". Its black part is
/// light on a dark screen, and its red part stays red.
class AppFileIcon extends StatelessWidget {
  final String name;
  final double size;

  const AppFileIcon(this.name, {super.key, required this.size});

  @override
  Widget build(BuildContext context) => SvgPicture(
    SvgAssetLoader(
      'assets/icons/$name.svg',
      colorMapper: _BlackMapper(AppColors.navSelected),
    ),
    width: size,
    height: size,
  );
}

class _BlackMapper extends ColorMapper {
  final Color replacement;

  const _BlackMapper(this.replacement);

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) => color.computeLuminance() < 0.02 ? replacement : color;

  // Part of the key in the cache of the icons.
  @override
  bool operator ==(Object other) =>
      other is _BlackMapper && other.replacement == replacement;

  @override
  int get hashCode => replacement.hashCode;
}
