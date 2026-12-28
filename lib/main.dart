import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/settings/app_settings.dart';
import 'features/auth/providers/session_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppConfig.check();
  final container = ProviderContainer();
  // Known before the first frame, so nothing flashes.
  await container.read(settingsProvider.notifier).load();
  await container.read(sessionProvider.future);
  runApp(
    UncontrolledProviderScope(container: container, child: const AssahabaApp()),
  );
}
