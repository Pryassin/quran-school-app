import 'package:flutter/foundation.dart';

abstract final class AppConfig {
  /// Address of the backend. Change it when building the app:
  /// `flutter build apk --dart-define=API_BASE_URL=https://example.com`
  ///
  /// The default is the backend on the developer's computer. An Android phone
  /// or emulator reaches it after `adb reverse tcp:5102 tcp:5102`.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:5102',
  );

  /// Stops a released app from sending passwords over an unprotected
  /// connection.
  static void check() {
    if (kReleaseMode && !apiBaseUrl.startsWith('https://')) {
      throw StateError('Release builds need an https API_BASE_URL.');
    }
  }
}
