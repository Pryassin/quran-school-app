import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/providers/session_provider.dart';
import '../l10n/app_language.dart';

/// Temporary page for a destination that is not built yet.
class ComingSoonScreen extends ConsumerWidget {
  final String title;
  final bool showLogout;

  const ComingSoonScreen({
    super.key,
    required this.title,
    this.showLogout = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(t('Coming soon')),
            if (showLogout)
              TextButton(
                onPressed: () => ref.read(sessionProvider.notifier).logout(),
                child: Text(t('Log out')),
              ),
          ],
        ),
      ),
    );
  }
}
