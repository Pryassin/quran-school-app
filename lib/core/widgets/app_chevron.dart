import 'package:flutter/material.dart';

/// Arrow that points to the next page. Figma uses the left arrow, rotated
/// 180 degrees.
class AppChevron extends StatelessWidget {
  final Color? color;

  const AppChevron({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    return RotatedBox(
      quarterTurns: 2,
      child: Image.asset(
        'assets/icons/arrow_left.png',
        width: 24,
        height: 24,
        color: color,
      ),
    );
  }
}
