import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_school_app/app.dart';
import 'package:quran_school_app/core/widgets/app_spinner.dart';
import 'package:quran_school_app/features/auth/data/auth_repository.dart';
import 'package:quran_school_app/features/auth/presentation/login_screen.dart';
import 'package:quran_school_app/features/auth/providers/session_provider.dart';
import 'package:quran_school_app/features/student/presentation/student_home_screen.dart';
import 'package:quran_school_app/shared/models/user_session.dart';

import '../../support/app_tester.dart';

UserSession _session({
  String role = 'Student',
  Duration validFor = const Duration(hours: 8),
}) {
  final expiry = DateTime.now().add(validFor).millisecondsSinceEpoch ~/ 1000;
  final payload = base64Url.encode(utf8.encode(jsonEncode({'exp': expiry})));
  return UserSession(
    token: 'header.$payload.signature',
    username: 'student1',
    fullName: 'Amine Sample',
    role: role,
  );
}

class _FakeAuthRepository implements AuthRepository {
  var answer = Completer<UserSession>();
  final calls = <(String, String)>[];

  @override
  Future<UserSession> login(String username, String password) {
    calls.add((username, password));
    return answer.future;
  }

  @override
  Future<UserSession?> refresh(String refreshToken) async => null;

  @override
  Future<void> logout(String refreshToken) async {}
}

void main() {
  late _FakeAuthRepository repository;

  Future<void> openApp(WidgetTester tester, {String? saved}) async {
    FlutterSecureStorage.setMockInitialValues({'session': ?saved});
    repository = _FakeAuthRepository();
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    await container.read(sessionProvider.future);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AssahabaApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> submit(
    WidgetTester tester, {
    String username = '',
    String password = '',
  }) async {
    await tester.enterText(find.byType(TextField).first, username);
    await tester.enterText(find.byType(TextField).last, password);
    await tester.tap(find.text('Log in'));
    await tester.pump();
  }

  Future<String?> savedSession() =>
      const FlutterSecureStorage().read(key: 'session');

  testWidgets('asks for the missing username and password', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your username.'), findsOneWidget);

    await submit(tester, username: 'student1');
    await tester.pumpAndSettle();
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(repository.calls, isEmpty);
  });

  testWidgets('logs in, saves the session and logs out', (tester) async {
    await openApp(tester);
    await submit(tester, username: ' student1 ', password: ' secret ');
    expect(find.byType(AppSpinner), findsOneWidget);
    expect(repository.calls, [('student1', ' secret ')]);

    final session = _session();
    repository.answer.complete(session);
    await tester.pumpAndSettle();
    expect(find.byType(StudentHomeScreen), findsOneWidget);
    // Exactly these fields, so the password is not saved.
    expect(jsonDecode((await savedSession())!), session.toJson());

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tapText('Log Out');
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(await savedSession(), isNull);
  });

  for (final (failure, message) in [
    (LoginFailure.wrongCredentials, 'Wrong username or password. Try again.'),
    (
      LoginFailure.noConnection,
      "Can't connect. Check your internet and try again.",
    ),
    (LoginFailure.tooManyTries, 'Too many tries. Wait a moment and try again.'),
    (
      LoginFailure.blocked,
      'Too many wrong passwords. Wait 15 minutes and try again.',
    ),
    (LoginFailure.unknown, 'Something went wrong. Try again.'),
  ]) {
    testWidgets('explains ${failure.name}, until the text changes', (
      tester,
    ) async {
      await openApp(tester);
      await submit(tester, username: 'student1', password: 'secret');
      repository.answer.completeError(LoginException(failure));
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);

      await tester.enterText(find.byType(TextField).last, 'other');
      await tester.pump();
      expect(find.text(message), findsNothing);
    });
  }

  testWidgets('opens on Home with a saved session', (tester) async {
    await openApp(tester, saved: jsonEncode(_session().toJson()));
    expect(find.byType(StudentHomeScreen), findsOneWidget);
  });

  testWidgets('ignores an expired or damaged session', (tester) async {
    final expired = _session(validFor: const Duration(minutes: -1));
    for (final saved in [jsonEncode(expired.toJson()), 'damaged']) {
      await tester.pumpWidget(const SizedBox());
      await openApp(tester, saved: saved);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(await savedSession(), isNull);
    }
  });

  testWidgets('keeps other roles out of the student screens', (tester) async {
    await openApp(tester, saved: jsonEncode(_session(role: 'Admin').toJson()));
    expect(find.byType(StudentHomeScreen), findsNothing);
    expect(find.text('Log out'), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await openApp(tester);
    expect(tester.takeException(), isNull);
  });
}
