import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_school_app/core/l10n/app_language.dart';
import 'package:quran_school_app/core/l10n/french.dart';
import 'package:quran_school_app/core/utils/date_format.dart';

final _call = RegExp(r"""\bt\(\s*((?:(?:'(?:[^'\\]|\\.)*'|"[^"]*")\s*)+)""");
final _literal = RegExp(r"""(?:'((?:[^'\\]|\\.)*)'|"([^"]*)")""");
final _value = RegExp(r'\{\w+\}');

/// The English texts in the code: "t('Save')".
Set<String> _textsInCode() => {
  for (final file in Directory('lib').listSync(recursive: true))
    if (file is File && file.path.endsWith('.dart'))
      for (final call in _call.allMatches(file.readAsStringSync()))
        [for (final part in _literal.allMatches(call[1]!)) part[1] ?? part[2]!]
            .join()
            .replaceAll(r'\n', '\n'),
};

void main() {
  tearDown(() => AppLanguage.current = AppLanguage.english);

  test('every text has a French translation', () {
    final texts = _textsInCode();
    expect(texts.length, greaterThan(200));
    expect(texts.difference(french.keys.toSet()), isEmpty);
  });

  test('no text is shown without t()', () {
    final plain = RegExp(
      r"""(?:Text\(|label: |title: |message: )\s*['"][A-Z].*""",
    );
    expect([
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart'))
          for (final match in plain.allMatches(file.readAsStringSync()))
            if (!match[0]!.toUpperCase().contains('COMPANIONS SCHOOL') &&
                !match[0]!.contains('Assahaba Islamic Center'))
              '${file.path}: ${match[0]}',
    ], isEmpty);
  });

  test('a translation keeps the values and the green words', () {
    for (final MapEntry(key: english, value: translated) in french.entries) {
      Set<String?> values(String text) => {
        for (final match in _value.allMatches(text)) match[0],
      };
      expect(values(translated), values(english), reason: english);
      expect(
        '*'.allMatches(translated).length,
        '*'.allMatches(english).length,
        reason: english,
      );
    }
  });

  test('fills in the values', () {
    expect(t('{count} Classes', {'count': 3}), '3 Classes');
    AppLanguage.current = AppLanguage.french;
    expect(t('{count} Classes', {'count': 3}), '3 cours');
  });

  test('writes the dates in the language', () {
    final date = DateTime(2025, 12, 5);
    expect(formatLongDate(date), 'Dec 05, 2025');
    AppLanguage.current = AppLanguage.french;
    expect(formatLongDate(date), '05 Déc 2025');
  });
}
