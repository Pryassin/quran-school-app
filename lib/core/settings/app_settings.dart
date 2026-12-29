import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../l10n/app_language.dart';

/// What the person chose on Profile. It stays after a logout.
class AppSettings {
  /// Null follows the phone.
  final AppLanguage? language;
  final ThemeMode themeMode;

  const AppSettings({this.language, this.themeMode = ThemeMode.system});
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<AppSettings> {
  static const _storage = FlutterSecureStorage();
  static const _languageKey = 'language';
  static const _themeKey = 'theme';

  @override
  AppSettings build() => const AppSettings();

  /// Reads the saved settings. Called once, before the first frame.
  Future<void> load() async {
    try {
      final language = await _storage.read(key: _languageKey);
      final theme = await _storage.read(key: _themeKey);
      state = AppSettings(
        language: AppLanguage.fromCode(language),
        themeMode: ThemeMode.values.asNameMap()[theme] ?? ThemeMode.system,
      );
    } catch (_) {
      // Damaged data: the app follows the phone.
    }
  }

  Future<void> setLanguage(AppLanguage? language) {
    state = AppSettings(language: language, themeMode: state.themeMode);
    return _save(_languageKey, language?.code);
  }

  Future<void> setThemeMode(ThemeMode mode) {
    state = AppSettings(language: state.language, themeMode: mode);
    return _save(_themeKey, mode == ThemeMode.system ? null : mode.name);
  }

  Future<void> _save(String key, String? value) async {
    try {
      // A null value removes the key.
      await _storage.write(key: key, value: value);
    } catch (_) {
      // The choice still works until the app is closed.
    }
  }
}
