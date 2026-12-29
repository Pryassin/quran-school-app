import 'package:flutter/material.dart';

import 'app_state_message.dart';

/// An [AppStateMessage] in place of the content of a screen. It can be pulled
/// down to refresh.
class AppMessagePage extends StatelessWidget {
  final double top;
  final AppStateMessage message;

  const AppMessagePage({super.key, this.top = 108, required this.message});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(top: top, bottom: 24),
      child: message,
    );
  }
}
