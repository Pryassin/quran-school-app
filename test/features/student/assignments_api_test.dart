import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:quran_school_app/app.dart';
import 'package:quran_school_app/core/router/app_router.dart';
import 'package:quran_school_app/features/auth/presentation/login_screen.dart';
import 'package:quran_school_app/shared/screens/pdf_screen.dart';
import 'package:quran_school_app/shared/providers/homework_draft_provider.dart';
import 'package:quran_school_app/features/student/providers/student_assignments_provider.dart';
import 'package:quran_school_app/shared/models/assignment_model.dart';
import 'package:quran_school_app/shared/models/homework_draft.dart';
import 'package:quran_school_app/shared/models/homework_exception.dart';

import '../../support/app_tester.dart';
import '../../support/fake_backend.dart';

String _day(int offset) => DateTime.now()
    .toUtc()
    .add(Duration(days: offset))
    .toIso8601String()
    .substring(0, 10);

Map<String, Object?> _assignment(
  String id, {
  int dueIn = 7,
  Map<String, Object?>? submission,
}) => {
  'id': id,
  'title': 'Homework $id',
  'description': 'Read the lesson.',
  'dueDate': _day(dueIn),
  'subjectName': 'Arabic',
  'teacherName': 'Dr. Mohamed Abdelli',
  'submission': submission,
};

void main() {
  late FakeBackend backend;
  late ProviderContainer container;

  Future<void> logIn() async {
    backend = FakeBackend();
    container = await logInStudent(backend);
  }

  test('reads assignments and their status', () async {
    await logIn();
    backend.answers['GET assignments/my'] = (
      200,
      [
        _assignment('today', dueIn: 0),
        _assignment('late', dueIn: -1),
        _assignment('sent', submission: {'grade': null, 'remarks': null}),
        _assignment('graded', submission: {'grade': 85, 'remarks': 'Good'}),
      ],
    );
    final items = await container.read(studentAssignmentsProvider.future);
    expect(backend.requests.single.headers['Authorization'], startsWith('Bea'));
    expect(items.map((item) => item.status), [
      AssignmentStatus.pending,
      AssignmentStatus.pending,
      AssignmentStatus.submitted,
      AssignmentStatus.graded,
    ]);
    expect(items.map((item) => item.canSubmit), [true, false, false, false]);
    expect(items.last.grade, 85);
  });

  test('reads what the student sent, with its formatting', () async {
    const answer = WrittenAnswer(
      title: 'Title',
      text: 'abc',
      align: TextAlign.left,
      styles: [
        AnswerStyle(bold: true, color: Color(0xFF1E7F5C)),
        AnswerStyle(),
        AnswerStyle(italic: true),
      ],
    );
    final item = StudentAssignment.fromJson(
      _assignment(
        'sent',
        submission: {
          'answerTitle': answer.title,
          'answerText': answer.text,
          'answerFormat': answer.formatJson,
          'files': [
            {
              'id': 'f1',
              'fileName': 'work.pdf',
              'contentType': 'application/pdf',
              'sizeInBytes': 2048,
            },
          ],
        },
      ),
    );
    final sent = item.submission!;
    expect(sent.answer.title, 'Title');
    expect(sent.answer.text, 'abc');
    expect(sent.answer.styles, answer.styles);
    expect(sent.answer.align, TextAlign.left);
    expect(sent.files.single.name, 'work.pdf');
    expect(sent.files.single.isImage, isFalse);
  });

  test('reads the instructions and files of the teacher', () {
    final item = StudentAssignment.fromJson({
      ..._assignment('new'),
      'descriptionFormat': '{"runs":[{"start":0,"end":4,"bold":true}]}',
      'files': [
        {
          'id': 'f1',
          'fileName': 'lesson.pdf',
          'contentType': 'application/pdf',
          'sizeInBytes': 2048,
        },
      ],
    });
    expect(item.instructions.text, 'Read the lesson.');
    expect(item.instructions.styles.first.bold, isTrue);
    expect(item.instructions.styles.last.bold, isFalse);
    expect(item.files.single.name, 'lesson.pdf');
  });

  test('keeps the text when its formatting cannot be read', () {
    for (final format in [
      null,
      'broken',
      '[]',
      '{"runs":[{"start":0,"end":99}]}',
    ]) {
      final answer = WrittenAnswer.fromFormat(
        title: '',
        text: 'abc',
        formatJson: format,
      );
      expect(answer.text, 'abc');
      expect(answer.styles, hasLength(3));
    }
  });

  testWidgets('shows the sent homework in the details', (tester) async {
    await logIn();
    backend.answers['GET assignments/my'] = (
      200,
      [
        _assignment(
          'sent',
          submission: {
            'answerTitle': 'My title',
            'answerText': 'My answer',
            'files': [
              {
                'id': 'f1',
                'fileName': 'work.pdf',
                'contentType': 'application/pdf',
                'sizeInBytes': 2048,
              },
              {
                'id': 'f2',
                'fileName': 'photo.jpg',
                'contentType': 'image/jpeg',
                'sizeInBytes': 3,
              },
            ],
          },
        ),
      ],
    );
    backend.answers['GET files/f2'] = (404, null);
    backend.answers['GET files/f1'] = (500, null);
    await tester.openApp(container);
    container.read(appRouterProvider).go('/student/assignments/sent');
    await tester.pumpAndSettle();
    expect(find.text('Your homework:'), findsOneWidget);
    expect(find.text('My title'), findsOneWidget);
    expect(find.text('My answer'), findsOneWidget);
    expect(find.text('work.pdf'), findsOneWidget);
    expect(find.text('2 KB'), findsOneWidget);
    // A photo that did not load can be loaded again.
    expect(backend.count('GET files/f2'), 1);
    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();
    expect(backend.count('GET files/f2'), 2);

    await tester.tapText('work.pdf');
    await tester.pumpAndSettle();
    expect(find.byType(PdfScreen), findsOneWidget);
    expect(find.text('This PDF could not be loaded'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Your homework:'), findsOneWidget);
  });

  group('sending homework', () {
    late XFile photo;

    setUp(() async {
      await logIn();
      final folder = await Directory.systemTemp.createTemp('homework');
      addTearDown(() => folder.delete(recursive: true));
      photo = XFile('${folder.path}/photo.jpg');
      await File(photo.path).writeAsBytes([1, 2, 3]);
      backend.answers['POST files/upload'] = (200, {'id': 'file-1'});
      backend.answers['POST submissions'] = (200, 'submission-1');
    });

    test('sends the files, the answer and its formatting', () async {
      await container
          .read(studentAssignmentsRepositoryProvider)
          .submitHomework(
            'a1',
            HomeworkDraft(
              answer: const WrittenAnswer(
                title: ' Title ',
                text: 'abc',
                align: TextAlign.left,
                styles: [
                  AnswerStyle(bold: true),
                  AnswerStyle(bold: true),
                  AnswerStyle(),
                ],
              ),
              photos: [photo],
            ),
            {},
          );
      expect(backend.bodies.first, contains('filename="photo.jpg"'));
      final body = jsonDecode(backend.bodies.last) as Map<String, dynamic>;
      expect(jsonDecode(body.remove('answerFormat') as String), {
        'align': 'left',
        'runs': [
          {'start': 0, 'end': 2, 'bold': true},
        ],
      });
      expect(body, {
        'assignmentId': 'a1',
        'answerTitle': 'Title',
        'answerText': 'abc',
        'fileIds': ['file-1'],
      });
    });

    test('does not send a file twice after a failure', () async {
      final repository = container.read(studentAssignmentsRepositoryProvider);
      final uploadedIds = Map<XFile, String>.identity();
      final draft = HomeworkDraft(photos: [photo]);
      Future<void> send() =>
          repository.submitHomework('a1', draft, uploadedIds);

      backend.answers['POST submissions'] = (500, null);
      await expectLater(send(), throwsA(isA<HomeworkException>()));
      backend.answers['POST submissions'] = (200, 'submission-1');
      await send();
      expect(backend.count('POST files/upload'), 1);
      expect(backend.count('POST submissions'), 2);
    });

    for (final (code, failure) in [
      ('Submission.AlreadySubmitted', HomeworkFailure.alreadySent),
      ('Assignment.PastDueDate', HomeworkFailure.pastDue),
      ('Something.Else', HomeworkFailure.unknown),
    ]) {
      test('explains $code', () async {
        backend.answers['POST submissions'] = (400, {'type': code});
        await expectLater(
          container
              .read(studentAssignmentsRepositoryProvider)
              .submitHomework('a1', HomeworkDraft(photos: [photo]), {}),
          throwsA(
            isA<HomeworkException>().having(
              (e) => e.failure,
              'failure',
              failure,
            ),
          ),
        );
      });
    }
  });

  testWidgets('returns to the login when the session ends, and keeps the '
      'homework', (tester) async {
    await logIn();
    container
        .read(homeworkDraftProvider('a1').notifier)
        .setAnswer(const WrittenAnswer(text: 'My answer'));
    backend.answers['GET assignments/my'] = (401, null);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AssahabaApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Assignments'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Your session ended. Log in again.'), findsOneWidget);
    expect(
      container.read(homeworkDraftProvider('a1')).answer.text,
      'My answer',
    );
    expect(await const FlutterSecureStorage().read(key: 'session'), isNull);
  });
}
