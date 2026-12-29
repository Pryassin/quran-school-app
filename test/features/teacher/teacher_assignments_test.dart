import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:quran_school_app/core/utils/date_format.dart';
import 'package:quran_school_app/core/widgets/app_success_screen.dart';
import 'package:quran_school_app/features/teacher/providers/teacher_assignments_provider.dart';
import 'package:quran_school_app/shared/models/homework_exception.dart';
import 'package:quran_school_app/shared/providers/homework_draft_provider.dart';

import '../../support/app_tester.dart';
import '../../support/fake_backend.dart';
import '../../support/teacher_data.dart';

const _list = 'GET assignments/teaching';

Map<String, Object?> _assignment({String title = 'Homework 1'}) => {
  'id': 'a1',
  'allocationId': 'Class A Tajweed',
  'className': 'Class A',
  'subjectName': 'Tajweed',
  'title': title,
  'description': 'Read the lesson',
  'descriptionFormat': '{"runs":[{"start":0,"end":4,"bold":true}]}',
  'dueDate': '2025-12-05',
  'files': [
    {
      'id': 'f1',
      'fileName': 'lesson.pdf',
      'contentType': 'application/pdf',
      'sizeInBytes': 2048,
    },
  ],
};

void main() {
  late FakeBackend backend;
  late ProviderContainer container;

  setUp(() async {
    backend = FakeBackend();
    container = await logInTeacher(backend);
    backend.answers['GET allocations/my'] = (
      200,
      [teacherGroup('Class A', 'Tajweed'), teacherGroup('Class B', 'Quran')],
    );
    backend.answers[_list] = (200, [_assignment()]);
  });

  Map<String, dynamic> lastBody(String method) => jsonDecode(
    backend.bodies[backend.requests.lastIndexWhere(
      (request) => request.method == method,
    )],
  ) as Map<String, dynamic>;

  Future<void> openAssignments(WidgetTester tester) async {
    await tester.openApp(container);
    await tester.tapText('Assignments');
    await tester.pumpAndSettle();
  }

  Future<void> writeText(WidgetTester tester, String title, String text) async {
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), title);
    await tester.enterText(fields.at(1), text);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
  }

  testWidgets('creates an assignment', (tester) async {
    backend.answers[_list] = (200, <Object?>[]);
    await openAssignments(tester);
    expect(find.text('No recent homeworks'), findsOneWidget);
    await tester.tapText('New');
    await tester.pumpAndSettle();

    Future<void> expectProblem(String problem) async {
      await tester.tapText('Continue');
      await tester.pumpAndSettle();
      expect(find.text(problem), findsOneWidget);
    }

    await expectProblem('Select a group first.');
    await tester.tapText('Group');
    await tester.pumpAndSettle();
    await tester.tapText('Class B');
    await tester.pumpAndSettle();
    expect(find.text('Class B - Quran'), findsOneWidget);

    await expectProblem('Select a date first.');
    await tester.tapText('Date');
    await tester.pumpAndSettle();
    await tester.tapText('Confirm');
    await tester.pumpAndSettle();
    final today = DateTime.now();
    expect(find.text(formatDate(today)), findsOneWidget);

    await expectProblem('Write a title first.');
    await tester.tapText('Title');
    await tester.pumpAndSettle();
    await writeText(tester, ' Homework 2 ', 'Read');

    await tester.tapText('Continue');
    await tester.pumpAndSettle();
    expect(find.text('Preview'), findsOneWidget);
    backend.answers['POST assignments'] = (500, null);
    await tester.tapText('Submit');
    await tester.pumpAndSettle();
    expect(
      find.text('Could not send your homework. Try again.'),
      findsOneWidget,
    );

    backend.answers['POST assignments'] = (200, 'a2');
    backend.answers[_list] = (200, [_assignment(title: 'Homework 2')]);
    await tester.tapText('Submit');
    await tester.pumpAndSettle();
    expect(find.byType(AppSuccessScreen), findsOneWidget);
    expect(lastBody('POST'), {
      'allocationId': 'Class B Quran',
      'title': 'Homework 2',
      'description': 'Read',
      'descriptionFormat': '{"align":"justify","runs":[]}',
      'dueDate': formatApiDate(today),
      'fileIds': <Object?>[],
    });
    expect(
      container.read(homeworkDraftProvider(newAssignmentId)).dueDate,
      null,
    );

    await tester.tapText('Back to recent');
    await tester.pumpAndSettle();
    expect(find.text('Homework 2'), findsOneWidget);
  });

  testWidgets('changes an assignment', (tester) async {
    await openAssignments(tester);
    expect(find.text('05-12-2025'), findsOneWidget);
    await tester.tapText('Homework 1');
    await tester.pumpAndSettle();
    expect(find.text('Read the lesson', findRichText: true), findsOneWidget);
    expect(find.text('lesson.pdf'), findsOneWidget);

    await tester.tapText('Edit');
    await tester.pumpAndSettle();
    expect(find.text('Class A - Tajweed'), findsOneWidget);
    // The date is over, and can stay.
    await tester.tapText('05-12-2025');
    await tester.pumpAndSettle();
    await tester.tapText('Cancel');
    await tester.pumpAndSettle();
    await tester.tapText('Continue');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove PDF'));
    await tester.pumpAndSettle();
    expect(find.text('lesson.pdf'), findsNothing);

    backend.answers['PUT assignments/a1'] = (200, null);
    await tester.tapText('Submit');
    await tester.pumpAndSettle();
    expect(find.byType(AppSuccessScreen), findsOneWidget);
    expect(lastBody('PUT'), {
      'title': 'Homework 1',
      'description': 'Read the lesson',
      'descriptionFormat':
          '{"align":"justify","runs":[{"start":0,"end":4,"bold":true}]}',
      'dueDate': '2025-12-05',
      'fileIds': <Object?>[],
    });
  });

  test(
    'keeps the files that were sent before, and sends new ones once',
    () async {
      final folder = await Directory.systemTemp.createTemp('homework');
      addTearDown(() => folder.delete(recursive: true));
      final photo = XFile('${folder.path}/photo.jpg');
      await File(photo.path).writeAsBytes([1, 2, 3]);
      final assignments = await container.read(
        teacherAssignmentsProvider.future,
      );
      container
          .read(homeworkDraftProvider('a1').notifier)
          .start(assignments.single.toDraft().copyWith(photos: [photo]));
      backend.answers['POST files/upload'] = (200, {'id': 'f2'});
      backend.answers['PUT assignments/a1'] = (500, null);
      await expectLater(
        container.read(saveAssignmentProvider)('a1'),
        throwsA(isA<HomeworkException>()),
      );
      backend.answers['PUT assignments/a1'] = (200, null);
      await container.read(saveAssignmentProvider)('a1');
      expect(backend.count('POST files/upload'), 1);
      expect(lastBody('PUT')['fileIds'], ['f1', 'f2']);
    },
  );

  testWidgets('deletes an assignment after asking', (tester) async {
    await openAssignments(tester);
    await tester.tapText('Homework 1');
    await tester.pumpAndSettle();
    await tester.tapText('Delete');
    await tester.pumpAndSettle();
    await tester.tapText('No, Cancel');
    await tester.pumpAndSettle();
    expect(backend.count('DELETE assignments/a1'), 0);

    await tester.tapText('Delete');
    await tester.pumpAndSettle();
    backend.answers['DELETE assignments/a1'] = (200, null);
    backend.answers[_list] = (200, <Object?>[]);
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(find.text('No recent homeworks'), findsOneWidget);
    expect(find.text('Homework deleted'), findsOneWidget);
  });

  testWidgets('opens the assignment from the homework of a student', (
    tester,
  ) async {
    backend.answers['GET submissions/group/Class A Tajweed'] = (
      200,
      [
        {
          'id': 's1',
          'assignmentId': 'a1',
          'assignmentTitle': 'Homework 1',
          'studentName': 'Amine Sample',
          'answerText': 'My answer',
          'submittedAt': DateTime.now().toUtc().toIso8601String(),
        },
      ],
    );
    await tester.openApp(container);
    await tester.tapText('Your\nHomeworks');
    await tester.pumpAndSettle();
    await tester.tapText('Class A');
    await tester.pumpAndSettle();
    await tester.tapText('Evaluate');
    await tester.pumpAndSettle();
    await tester.tapText('View homework');
    await tester.pumpAndSettle();
    expect(find.text('Assignment Preview'), findsOneWidget);
    expect(find.text('lesson.pdf'), findsOneWidget);
    expect(find.text('Edit'), findsNothing);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('My answer'), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.useSmallPhone();
    await openAssignments(tester);
    expect(tester.takeException(), isNull);
    await tester.tapText('Homework 1');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('Edit'), 200);
    await tester.tapText('Edit');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tapText('05-12-2025');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tapText('Cancel');
    await tester.pumpAndSettle();
    await tester.tapText('Continue');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
