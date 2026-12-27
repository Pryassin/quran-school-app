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
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              // Figma: 32 px below. The button adds 4 px around itself.
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 28),
              child: button,
            ),
          ),
        ),
      ],
    );
  }
}
