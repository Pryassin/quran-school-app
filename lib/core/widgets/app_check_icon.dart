import 'package:flutter/widgets.dart';

/// Marks what is selected. Figma: 18 px.
class AppCheckIcon extends StatelessWidget {
  final Color color;

  const AppCheckIcon({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/icons/check.png',
      width: 18,
      height: 18,
      color: color,
    );
  }
}
