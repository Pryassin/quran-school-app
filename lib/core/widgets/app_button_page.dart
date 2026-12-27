import 'package:flutter/material.dart';

import 'app_wide_button.dart';

/// Scrolling content with a button that stays at the bottom of the screen when
/// the content is short.
class AppButtonPage extends StatelessWidget {
  final List<Widget> children;
  final AppWideButton button;

  const AppButtonPage({
    super.key,
    required this.children,
    required this.button,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Padding(
            // Figma: 32 px below. The button adds 4 px around itself.
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
                Padding(padding: const EdgeInsets.only(top: 24), child: button),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
