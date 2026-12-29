import 'french.dart';

enum AppLanguage {
  english('en', 'English'),
  french('fr', 'Français');

  final String code;

  /// In the language itself, so everybody finds their own.
  final String name;

  const AppLanguage(this.code, this.name);

  static AppLanguage? fromCode(String? code) {
    for (final language in values) {
      if (language.code == code) return language;
    }
    return null;
  }

  /// The language of the texts. Only the app itself changes it, and then
  /// builds every screen again.
  static AppLanguage current = english;
}

/// [text] in the chosen language. "{name}" in it is replaced by
/// `values['name']`. A test checks that every text has a translation.
String t(String text, [Map<String, Object> values = const {}]) {
  var result = switch (AppLanguage.current) {
    AppLanguage.english => text,
    AppLanguage.french => french[text] ?? text,
  };
  for (final MapEntry(:key, :value) in values.entries) {
    result = result.replaceAll('{$key}', '$value');
  }
  return result;
}
