import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_school_app/core/l10n/app_language.dart';
import 'package:quran_school_app/core/settings/app_settings.dart';
import 'package:quran_school_app/core/theme/app_colors.dart';
import 'package:quran_school_app/core/utils/date_format.dart';
import 'package:quran_school_app/core/widgets/app_wide_button.dart';
import 'package:quran_school_app/features/parent/presentation/parent_home_screen.dart';

import '../../support/app_tester.dart';
import '../../support/fake_backend.dart';

const _path = 'parents/agreements';
const _get = 'GET $_path';
const _agree = 'POST $_path';
const _refuse = 'POST $_path/refuse';
const _withdraw = 'POST $_path/g1/withdraw';
const _title = 'Before we open an account for your child';

(int, Object?) _mine({
  bool hasAnswered = true,
  bool hasRefused = false,
  List<Object?> children = const [],
}) => (
  200,
  {
    'textVersion': 1,
    'hasAnswered': hasAnswered,
    'hasRefused': hasRefused,
    'children': children,
  },
);

/// Invented children.
Map<String, Object?> _child(
  String name, {
  String? id = 'g1',
  String? studentId = 's1',
  String status = 'Agreed',
  bool mustAnswer = false,
}) => {
  'id': id,
  'studentId': studentId,
  'childName': name,
  'parentName': 'Karim Bensalem',
  'status': status,
  'decidedAt': id == null ? null : '2026-12-28T12:00:00Z',
  'textVersion': id == null ? null : 1,
  'language': id == null ? null : 'fr',
  'mustAnswer': mustAnswer,
};

final _waiting = _child(
  'Amine Bensalem',
  id: null,
  status: 'Waiting',
  mustAnswer: true,
);

void main() {
  late FakeBackend backend;
  late ProviderContainer container;

  setUp(() async {
    backend = FakeBackend();
    backend.answers.addAll({
      'GET parents/children': (200, const <Object?>[]),
      _get: _mine(hasAnswered: false),
      _agree: (200, null),
      _refuse: (200, null),
      _withdraw: (200, null),
    });
    container = await logInParent(backend);
  });

  tearDown(() {
    AppLanguage.current = AppLanguage.english;
    AppColors.isDark = false;
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      tap(tester, find.text(text));

  bool canConfirm(WidgetTester tester) =>
      tester.widget<AppWideButton>(find.byType(AppWideButton).last).onPressed !=
      null;

  Map<String, dynamic> lastBody() {
    final index = backend.requests.lastIndexWhere((r) => r.method == 'POST');
    return jsonDecode(backend.bodies[index]) as Map<String, dynamic>;
  }

  Future<void> openAgreements(WidgetTester tester) async {
    await tester.openApp(container);
    await tapText(tester, 'Profile');
    await tapText(tester, 'My agreements');
  }

  testWidgets('asks at the first login, and never ticks the box itself', (
    tester,
  ) async {
    await tester.openApp(container);
    expect(find.text(_title), findsOneWidget);
    expect(find.byType(ParentHomeScreen), findsNothing);
    expect(backend.count('GET parents/children'), 0);
    final box = find.byType(Checkbox);
    expect(tester.widget<Checkbox>(box).value, isFalse);
    expect(canConfirm(tester), isFalse);

    await tap(tester, box);
    expect(canConfirm(tester), isFalse);
    await tester.enterText(find.byType(TextField), ' Amine Bensalem ');
    await tester.pumpAndSettle();
    expect(canConfirm(tester), isTrue);
    await tap(tester, box);
    expect(canConfirm(tester), isFalse);
    await tap(tester, box);

    backend.answers[_get] = _mine(
      children: [_child('Amine Bensalem', studentId: null)],
    );
    await tapText(tester, 'Confirm');
    expect(lastBody(), {
      'textVersion': 1,
      'language': 'en',
      'children': [
        {'fullName': 'Amine Bensalem', 'agrees': true},
      ],
    });
    final today = formatLongDate(DateTime.now());
    expect(
      find.text('Your agreement for Amine Bensalem was saved on $today.'),
      findsOneWidget,
    );
    await tapText(tester, 'Continue');
    expect(find.byType(ParentHomeScreen), findsOneWidget);
  });

  testWidgets('saves one agreement for each of several children', (
    tester,
  ) async {
    await tester.openApp(container);
    await tester.enterText(find.byType(TextField), 'Amine Bensalem');
    await tap(tester, find.byType(Checkbox));
    await tapText(tester, 'Add another child');
    // The new child has its own box, which is empty.
    expect(canConfirm(tester), isFalse);
    await tester.enterText(find.byType(TextField).last, 'Sara Bensalem');
    await tester.pumpAndSettle();
    expect(find.textContaining('this information about Sara,'), findsOneWidget);
    expect(canConfirm(tester), isFalse);
    await tap(tester, find.byType(Checkbox).last);
    expect(canConfirm(tester), isTrue);

    await tapText(tester, 'Add another child');
    expect(canConfirm(tester), isFalse);
    await tap(tester, find.text('Remove this child').last);
    expect(find.byType(TextField), findsNWidgets(2));

    await tapText(tester, 'Confirm');
    expect(lastBody()['children'], [
      {'fullName': 'Amine Bensalem', 'agrees': true},
      {'fullName': 'Sara Bensalem', 'agrees': true},
    ]);
    expect(
      find.textContaining('for Amine Bensalem and Sara Bensalem were saved'),
      findsOneWidget,
    );
    expect(find.textContaining('open the 2 accounts'), findsOneWidget);

    backend.answers[_get] = _mine(
      children: [_child('Amine Bensalem', studentId: null)],
    );
    await tapText(tester, 'Agree for another child');
    expect(find.text(_title), findsOneWidget);
    // Only the first time has the choice to refuse.
    expect(find.text('I do not agree'), findsNothing);
  });

  testWidgets('keeps the form when the agreement was not saved', (
    tester,
  ) async {
    await tester.openApp(container);
    await tester.enterText(find.byType(TextField), 'Amine Bensalem');
    await tap(tester, find.byType(Checkbox));
    backend.answers[_agree] = (409, {'type': 'Agreement.OldText'});
    await tapText(tester, 'Confirm');
    expect(find.textContaining('This text has changed.'), findsOneWidget);
    backend.answers[_agree] = (500, null);
    await tapText(tester, 'Confirm');
    expect(find.text('Something went wrong. Try again.'), findsOneWidget);
    expect(find.text('Amine Bensalem'), findsOneWidget);
    expect(find.text('Thank you'), findsNothing);
  });

  testWidgets('a refusal sends no name, and can be changed later', (
    tester,
  ) async {
    await tester.openApp(container);
    await tester.enterText(find.byType(TextField), 'Amine Bensalem');
    await tapText(tester, 'I do not agree');
    await tapText(tester, 'Go back');
    expect(backend.count(_refuse), 0);

    await tapText(tester, 'I do not agree');
    backend.answers[_get] = _mine(hasRefused: true);
    await tap(tester, find.text('I do not agree').last);
    expect(lastBody(), {'textVersion': 1, 'language': 'en'});
    expect(find.text('No account'), findsOneWidget);
    expect(find.byType(ParentHomeScreen), findsNothing);

    await tapText(tester, 'Read it again');
    expect(find.text(_title), findsOneWidget);
    await tapText(tester, 'I do not agree');
    await tap(tester, find.text('I do not agree').last);
    await tapText(tester, 'Log Out');
    expect(find.text('Log in'), findsOneWidget);
  });

  testWidgets('asks for each student who had an account before', (
    tester,
  ) async {
    final sara = {..._waiting, 'childName': 'Sara Bensalem', 'studentId': 's2'};
    backend.answers[_get] = _mine(
      hasAnswered: false,
      children: [_waiting, sara],
    );
    await tester.openApp(container);
    expect(find.text('Do you agree for Amine?'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tap(tester, find.byType(Checkbox));
    await tapText(tester, 'Confirm');
    expect(lastBody()['children'], [
      {'studentId': 's1', 'agrees': true},
    ]);

    backend.answers[_get] = _mine(children: [_child('Amine Bensalem'), sara]);
    await tapText(tester, 'Continue');
    expect(find.text('Do you agree for Sara?'), findsOneWidget);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    await tapText(tester, 'I do not agree');
    expect(
      find.textContaining('Sara will no longer be able to log in'),
      findsOneWidget,
    );
    backend.answers[_get] = _mine(
      children: [
        _child('Amine Bensalem'),
        _child('Sara Bensalem', id: 'g2', status: 'Refused'),
      ],
    );
    await tap(tester, find.text('I do not agree').last);
    expect(lastBody()['studentId'], 's2');
    expect(find.byType(ParentHomeScreen), findsOneWidget);
  });

  testWidgets('asks again when the text has changed', (tester) async {
    backend.answers[_get] = _mine(
      children: [_child('Amine Bensalem', mustAnswer: true)],
    );
    await tester.openApp(container);
    expect(find.textContaining('has changed since you agreed'), findsOneWidget);
    await tap(tester, find.byType(Checkbox));
    await tapText(tester, 'Confirm');
    expect(lastBody()['children'], [
      {'agreementId': 'g1', 'agrees': true},
    ]);
  });

  testWidgets('shows an agreement, withdraws it and agrees again', (
    tester,
  ) async {
    backend.answers[_get] = _mine(children: [_child('Amine Bensalem')]);
    await openAgreements(tester);
    expect(find.text('Agreed on Dec 28, 2026'), findsOneWidget);
    await tapText(tester, 'Amine Bensalem');
    expect(find.text('Version 1, French'), findsOneWidget);
    expect(find.text('Karim Bensalem'), findsOneWidget);

    await tapText(tester, 'Withdraw my agreement');
    await tapText(tester, 'No, Cancel');
    expect(backend.count(_withdraw), 0);
    await tapText(tester, 'Withdraw my agreement');
    backend.answers[_get] = _mine(
      children: [_child('Amine Bensalem', status: 'Withdrawn')],
    );
    await tapText(tester, 'Withdraw');
    expect(backend.count(_withdraw), 1);
    const blocked = 'Amine can no longer log in. The school has been told.';
    expect(find.text(blocked), findsOneWidget);
    expect(find.text('Withdraw my agreement'), findsNothing);

    await tapText(tester, 'Agree again');
    expect(find.text('Do you agree for Amine?'), findsOneWidget);
    await tap(tester, find.byType(Checkbox));
    await tapText(tester, 'Confirm');
    backend.answers[_get] = _mine(children: [_child('Amine Bensalem')]);
    await tapText(tester, 'Continue');
    expect(find.text('Withdraw my agreement'), findsOneWidget);
  });

  testWidgets('opens the privacy policy before and after the answer', (
    tester,
  ) async {
    await tester.openApp(container);
    await tester.enterText(find.byType(TextField), 'Amine Bensalem');
    await tapText(tester, 'Read the full privacy policy');
    expect(find.text('Who can see your child’s information'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    // What was typed is still there.
    expect(find.text('Amine Bensalem'), findsOneWidget);
  });

  testWidgets('can try again when nothing could be loaded', (tester) async {
    backend.answers[_get] = (500, null);
    await tester.openApp(container);
    expect(find.text('Your agreements could not be loaded'), findsOneWidget);
    backend.answers[_get] = _mine();
    await tapText(tester, 'Try again');
    expect(find.byType(ParentHomeScreen), findsOneWidget);
  });

  testWidgets('follows the language and the dark mode of the app', (
    tester,
  ) async {
    await container
        .read(settingsProvider.notifier)
        .setLanguage(AppLanguage.french);
    await container
        .read(settingsProvider.notifier)
        .setThemeMode(ThemeMode.dark);
    await tester.openApp(container);
    expect(
      find.text('Avant d’ouvrir un compte pour votre enfant'),
      findsOneWidget,
    );
    expect(find.text('Ce que nous gardons'), findsOneWidget);
    expect(AppColors.isDark, isTrue);
    await tester.enterText(find.byType(TextField), 'Amine Bensalem');
    await tap(tester, find.byType(Checkbox));
    await tapText(tester, 'Confirmer');
    // The backend remembers which text the parent read.
    expect(lastBody()['language'], 'fr');
    expect(find.text('Merci'), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.useSmallPhone();
    await tester.openApp(container);
    expect(tester.takeException(), isNull);
    await tapText(tester, 'Add another child');
    expect(tester.takeException(), isNull);
    await tapText(tester, 'Read the full privacy policy');
    expect(tester.takeException(), isNull);
  });

  testWidgets('the agreements fit a small phone with large text', (
    tester,
  ) async {
    tester.useSmallPhone();
    backend.answers[_get] = _mine(
      children: [_child('Amine Bensalem', status: 'Withdrawn')],
    );
    await openAgreements(tester);
    expect(tester.takeException(), isNull);
    // The list only builds what is on the screen.
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    await tapText(tester, 'Amine Bensalem');
    expect(find.text('Version 1, French'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
