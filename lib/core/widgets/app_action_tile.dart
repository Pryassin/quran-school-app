import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_typography.dart';
import 'app_tappable.dart';

/// Action tile matching the Figma Student Home design (node 1-19108).
///
/// Tile 160 x 198: card 160 x 140 at Y58, corner radius 24, title at
/// X14, Y118. The icon is centered and sticks out above the card.
///
/// Icons are 4x PNGs because their frosted-glass blur is not supported
/// by flutter_svg. Each PNG has [_iconBleed] px of transparent margin on
/// every side for the glow; [iconWidth], [iconHeight] and [iconTop]
/// describe the artwork without that margin, as measured in Figma.
class AppActionTile extends StatelessWidget {
  static const double _iconBleed = 16;
  static const double _titleTop = 118;
  static const double _titleBottomGap = 24;

  /// Tile height for the current text size: 198 at the default size, and
  /// taller with larger system text so the two-line title stays inside.
  static double heightOf(BuildContext context) {
    final style = AppTypography.tileTitle;
    final lineHeight =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    return math.max(198, _titleTop + 2 * lineHeight + _titleBottomGap);
  }

  final String title;
  final Color backgroundColor;
  final String assetPath;
  final double iconWidth;
  final double iconHeight;
  final double iconTop;
  final VoidCallback onTap;

  const AppActionTile({
    super.key,
    required this.title,
    required this.backgroundColor,
    required this.assetPath,
    required this.iconWidth,
    required this.iconHeight,
    required this.iconTop,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppTappable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Colored card: 160 x 140 at Y58, corner radius 24. Grows with
          // the tile when the system text is larger.
          Positioned(
            left: 0,
            right: 0,
            top: 58,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
          // Title at X14, Y118. Shrinks if a word is wider than the tile,
          // so words are never cut or broken with larger system text.
          Positioned(
            left: 14,
            top: _titleTop,
            right: 8,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topLeft,
              child: Text(title, style: AppTypography.tileTitle),
            ),
          ),
          // Icon, centered, sticking out above the card.
          Positioned(
            top: iconTop - _iconBleed,
            left: 0,
            right: 0,
            child: Center(
              child: Image.asset(
                assetPath,
                width: iconWidth + 2 * _iconBleed,
                height: iconHeight + 2 * _iconBleed,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
