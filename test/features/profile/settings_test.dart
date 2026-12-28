import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_school_app/core/l10n/app_language.dart';
import 'package:quran_school_app/core/settings/app_settings.dart';
import 'package:quran_school_app/core/theme/app_colors.dart';

import '../../support/app_tester.dart';
import '../../support/fake_backend.dart';

void main() {
  late ProviderContainer container;

  setUp(() async {
    final backend = FakeBackend();
    container = await logInStudent(backend);
    backend.answers['GET profile'] = (200, {'email': 'amine@example.com'});
  });

  tearDown(() {
    AppLanguage.current = AppLanguage.english;
    AppColors.isDark = false;
  });

  Future<void> tapAndWait(WidgetTester tester, String text) async {
    await tester.tapText(text);
    await tester.pumpAndSettle();
  }

  Color? pageColor(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(Scaffold).first))
          .scaffoldBackgroundColor;

  testWidgets('changes the language on every tab', (tester) async {
    await tester.openApp(container);
    await tapAndWait(tester, 'Profile');
    await tapAndWait(tester, 'Language');
    await tapAndWait(tester, 'Français');
    expect(find.text('Informations personnelles'), findsOneWidget);
    // The person typed this.
    expect(find.text('amine@example.com'), findsOneWidget);
    await tapAndWait(tester, 'Accueil');
    expect(find.text('Votre\nprogression'), findsOneWidget);
    expect(find.text('Your\nProgress'), findsNothing);
  });

  testWidgets('changes the colors', (tester) async {
    await tester.openApp(container);
    expect(pageColor(tester), Colors.white);
    await tapAndWait(tester, 'Profile');
    await tapAndWait(tester, 'Dark mode');
    await tapAndWait(tester, 'On');
    expect(pageColor(tester), const Color(0xFF131215));
    await tapAndWait(tester, 'Dark mode');
    await tapAndWait(tester, 'Off');
    expect(pageColor(tester), Colors.white);
  });

  testWidgets('follows the phone until something is chosen', (tester) async {
    final phone = tester.platformDispatcher
      ..localeTestValue = const Locale('fr', 'DZ')
      ..platformBrightnessTestValue = Brightness.dark;
    addTearDown(phone.clearAllTestValues);
    await tester.openApp(container);
    expect(find.text('Accueil'), findsOneWidget);
    expect(AppColors.isDark, isTrue);

    phone.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(AppColors.isDark, isFalse);

    // A language that the app does not have.
    phone.localeTestValue = const Locale('de');
    phone.localesTestValue = const [Locale('de')];
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
  });

  test('keeps the choice for the next start', () async {
    final settings = container.read(settingsProvider.notifier);
    await settings.setLanguage(AppLanguage.french);
    await settings.setThemeMode(ThemeMode.dark);

    final next = ProviderContainer();
    addTearDown(next.dispose);
    await next.read(settingsProvider.notifier).load();
    expect(next.read(settingsProvider).language, AppLanguage.french);
    expect(next.read(settingsProvider).themeMode, ThemeMode.dark);

    await settings.setLanguage(null);
    expect(await const FlutterSecureStorage().read(key: 'language'), isNull);
  });
}
