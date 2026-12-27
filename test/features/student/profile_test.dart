import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:quran_school_app/features/auth/presentation/login_screen.dart';
import 'package:quran_school_app/features/student/presentation/student_edit_profile_screen.dart';
import 'package:quran_school_app/features/student/presentation/widgets/profile_photo.dart';
import 'package:quran_school_app/features/student/providers/student_profile_provider.dart';

import '../../support/app_tester.dart';
import '../../support/fake_backend.dart';

const _get = 'GET profile';
const _put = 'PUT profile';
const _putPhoto = 'PUT profile/photo';
const _profile = {
  'email': 'amine@example.com',
  'phoneNumber': '+1 555',
  'address': null,
};

void main() {
  late FakeBackend backend;
  late ProviderContainer container;

  setUp(() async {
    backend = FakeBackend();
    container = await logInStudent(backend);
    backend.answers[_get] = (200, _profile);
  });

  Future<void> openProfile(WidgetTester tester) async {
    await tester.openApp(container);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
  }

  Future<void> openEditor(WidgetTester tester) async {
    await openProfile(tester);
    final edit = find.byTooltip('Edit personal information');
    await tester.ensureVisible(edit);
    await tester.pumpAndSettle();
    await tester.tap(edit);
    await tester.pumpAndSettle();
  }

  Map<String, dynamic> lastBody(String request) => {
    for (final (index, item) in backend.requests.indexed)
      if ('${item.method} ${item.path}' == request)
        ...jsonDecode(backend.bodies[index]) as Map<String, dynamic>,
  };

  testWidgets('shows the contact details', (tester) async {
    await openProfile(tester);
    expect(find.text('Personal information'), findsOneWidget);
    expect(find.text('amine@example.com'), findsOneWidget);
    expect(find.text('+1 555'), findsOneWidget);
    expect(find.text('Not added yet'), findsOneWidget);
  });

  testWidgets('can be loaded again, and the rest still works', (tester) async {
    backend.answers[_get] = (500, null);
    await openProfile(tester);
    expect(find.text('Your information could not be loaded'), findsOneWidget);
    expect(find.text('Log Out'), findsOneWidget);
    expect(find.byTooltip('Edit personal information'), findsNothing);
    backend.answers[_get] = (200, _profile);
    await tester.tapText('Try again');
    await tester.pumpAndSettle();
    expect(find.text('amine@example.com'), findsOneWidget);
  });

  testWidgets('saves the changed details', (tester) async {
    await openEditor(tester);
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'wrong');
    await tester.tapText('Save');
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a valid email, or leave it empty.'),
      findsOneWidget,
    );
    expect(backend.count(_put), 0);

    await tester.enterText(fields.at(0), ' new@example.com ');
    await tester.enterText(fields.at(2), '31 Street');
    backend.answers[_put] = (500, null);
    await tester.tapText('Save');
    await tester.pumpAndSettle();
    expect(
      find.text('Could not save your information. Try again.'),
      findsOneWidget,
    );

    backend.answers[_put] = (200, null);
    backend.answers[_get] = (200, {..._profile, 'address': '31 Street'});
    await tester.tapText('Save');
    await tester.pumpAndSettle();
    expect(find.byType(StudentEditProfileScreen), findsNothing);
    expect(find.text('31 Street'), findsOneWidget);
    expect(lastBody(_put), {
      'email': 'new@example.com',
      'phoneNumber': '+1 555',
      'address': '31 Street',
    });
  });

  testWidgets('removes the photo', (tester) async {
    backend.answers[_get] = (200, {..._profile, 'photoId': 'photo'});
    backend.answers['GET files/photo'] = (404, null);
    backend.answers[_putPhoto] = (200, null);
    await openProfile(tester);
    expect(find.text('AS'), findsOneWidget, reason: 'the photo failed to load');

    await tester.tap(find.byType(ProfilePhoto));
    await tester.pumpAndSettle();
    expect(find.text('Take a photo'), findsOneWidget);
    expect(find.text('Choose from gallery'), findsOneWidget);
    backend.answers[_get] = (200, _profile);
    await tester.tapText('Remove photo');
    await tester.pumpAndSettle();
    expect(lastBody(_putPhoto), {'fileId': null});

    await tester.tap(find.byType(ProfilePhoto));
    await tester.pumpAndSettle();
    expect(find.text('Remove photo'), findsNothing);
  });

  test('uploads a photo and uses it', () async {
    final folder = await Directory.systemTemp.createTemp();
    addTearDown(() => folder.delete(recursive: true));
    final photo = XFile('${folder.path}/me.jpg');
    await File(photo.path).writeAsBytes([1, 2, 3]);
    backend.answers['POST files/upload'] = (200, {'id': 'photo'});
    backend.answers[_putPhoto] = (200, null);
    container.listen(studentProfileProvider, (_, _) {});
    await container.read(studentProfileProvider.future);

    backend.answers[_get] = (200, {..._profile, 'photoId': 'photo'});
    await container.read(studentProfileProvider.notifier).uploadPhoto(photo);

    expect(lastBody(_putPhoto), {'fileId': 'photo'});
    expect(container.read(studentProfileProvider).value?.photoId, 'photo');
  });

  testWidgets('asks to delete the account, and takes it back', (tester) async {
    const post = 'POST profile/deletion-request';
    const delete = 'DELETE profile/deletion-request';
    backend.answers[post] = (200, null);
    backend.answers[delete] = (200, null);
    await openProfile(tester);

    await tester.tapText('Delete Account');
    await tester.pumpAndSettle();
    await tester.tapText('Cancel');
    await tester.pumpAndSettle();
    expect(backend.count(post), 0);

    backend.answers[_get] = (
      200,
      {..._profile, 'deletionRequestedAt': '2026-12-27T10:00:00Z'},
    );
    await tester.tapText('Delete Account');
    await tester.pumpAndSettle();
    await tester.tapText('Send request');
    await tester.pumpAndSettle();
    expect(backend.count(post), 1);
    expect(find.text('Requested'), findsOneWidget);

    backend.answers[_get] = (200, _profile);
    await tester.tapText('Delete Account');
    await tester.pumpAndSettle();
    await tester.tapText('Cancel request');
    await tester.pumpAndSettle();
    expect(backend.count(delete), 1);
    expect(find.text('Requested'), findsNothing);
  });

  testWidgets('logs out when the school deleted the account', (tester) async {
    backend.answers[_get] = (404, {'type': 'User.NotFound'});
    await openProfile(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.useSmallPhone();
    await openEditor(tester);
    expect(find.byType(StudentEditProfileScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
