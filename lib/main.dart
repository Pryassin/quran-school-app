import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'features/auth/providers/session_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppConfig.check();
  final container = ProviderContainer();
  // Known before the first frame, so the login screen does not flash.
  await container.read(sessionProvider.future);
  runApp(
    UncontrolledProviderScope(container: container, child: const AssahabaApp()),
  );
}
