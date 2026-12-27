import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_school_app/core/utils/date_format.dart';
import 'package:quran_school_app/core/utils/grade_format.dart';
import 'package:quran_school_app/core/widgets/app_success_screen.dart';
import 'package:quran_school_app/features/teacher/presentation/widgets/homework_card.dart';

import '../../support/app_tester.dart';
import '../../support/fake_backend.dart';
import '../../support/teacher_data.dart';

const _homework = 'GET submissions/group/Class A Tajweed';

Map<String, Object?> _item(
  String id, {
  double? grade,
  String? remarks,
  DateTime? sentAt,
}) => {
  'id': id,
  'assignmentId': 'a1',
  'assignmentTitle': 'Homework $id',
  'studentName': 'Amine Sample',
  'answerText': 'My answer',
  'files': [
    {
      'id': 'f1',
      'fileName': 'work.pdf',
      'contentType': 'application/pdf',
      'sizeInBytes': 2048,
    },
  ],
  'grade': grade,
  'remarks': remarks,
  'submittedAt': (sentAt ?? DateTime.now()).toUtc().toIso8601String(),
};

void main() {
  late FakeBackend backend;
  late ProviderContainer container;

  setUp(() async {
    backend = FakeBackend();
    container = await logInTeacher(backend);
    backend.answers['GET allocations/my'] = (
      200,
      [teacherGroup('Class A', 'Tajweed', homeworkToGrade: 1)],
    );
    backend.answers[_homework] = (
      200,
      [_item('new'), _item('old', grade: 72.5, remarks: 'Good work')],
    );
  });

  Future<void> openList(WidgetTester tester) async {
    await tester.openApp(container);
    await tester.tapText('Your\nHomeworks');
    await tester.pumpAndSettle();
    await tester.tapText('Class A');
    await tester.pumpAndSettle();
  }

  test('reads and writes grades', () {
    expect(parseGrade('85'), 85);
    expect(parseGrade(' 85,5 '), 85.5);
    expect(parseGrade('100'), 100);
    for (final wrong in ['', 'a', '-1', '100.5']) {
      expect(parseGrade(wrong), isNull, reason: wrong);
    }
    expect(formatGrade(72.5), '72.5');
    expect(formatLongDate(DateTime(2026, 3, 3)), 'Mar 03, 2026');
  });

  testWidgets('shows which groups have homework to grade', (tester) async {
    backend.answers['GET allocations/my'] = (
      200,
      [
        teacherGroup('Class A', 'Tajweed', homeworkToGrade: 2),
        teacherGroup('Class B', 'Tajweed'),
      ],
    );
    await tester.openApp(container);
    await tester.tapText('Check Now');
    await tester.pumpAndSettle();
    expect(find.text('Class B'), findsOneWidget);
    expect(find.textContaining('pending'), findsOneWidget);
    expect(find.text('2 pending'), findsOneWidget);
  });

  testWidgets('separates the pending and the corrected', (tester) async {
    await openList(tester);
    expect(find.byType(HomeworkCard), findsOneWidget);
    expect(find.text('Homework new'), findsOneWidget);
    expect(find.text('Homework.PDF'), findsOneWidget);
    expect(find.text('Evaluate'), findsOneWidget);

    await tester.tapText('Corrected');
    await tester.pumpAndSettle();
    expect(find.text('Homework old'), findsOneWidget);
    expect(find.text('72.5/100'), findsOneWidget);
    expect(find.text('View'), findsOneWidget);
  });

  testWidgets('opens on the month of the homework to grade', (tester) async {
    final now = DateTime.now();
    final lastYear = DateTime(now.year - 1, 11, 15);
    backend.answers[_homework] = (200, [_item('late', sentAt: lastYear)]);
    await openList(tester);
    expect(find.text('Homework late'), findsOneWidget);

    await tester.tapText(formatMonth(now));
    await tester.pumpAndSettle();
    expect(find.text('No homeworks yet'), findsOneWidget);
    // Tapping the month again shows every month.
    await tester.tapText(formatMonth(now));
    await tester.pumpAndSettle();
    expect(find.text('Homework late'), findsOneWidget);
  });

  testWidgets('grades a homework', (tester) async {
    await openList(tester);
    await tester.tapText('Evaluate');
    await tester.pumpAndSettle();
    expect(find.text('My answer'), findsOneWidget);
    expect(find.text('work.pdf'), findsOneWidget);
    await tester.tapText('Evaluate');
    await tester.pumpAndSettle();

    await tester.tapText('Submit');
    await tester.pumpAndSettle();
    expect(find.text('Enter a grade from 0 to 100.'), findsOneWidget);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '85,5');
    await tester.enterText(fields.at(1), ' Well done ');
    backend.answers['POST submissions/new/grade'] = (500, null);
    await tester.tapText('Submit');
    await tester.pumpAndSettle();
    expect(
      find.text('Could not save your evaluation. Try again.'),
      findsOneWidget,
    );

    backend.answers['POST submissions/new/grade'] = (200, null);
    backend.answers[_homework] = (200, [_item('new', grade: 85.5)]);
    await tester.tapText('Submit');
    await tester.pumpAndSettle();
    expect(find.byType(AppSuccessScreen), findsOneWidget);
    final sent = backend.requests.lastIndexWhere((r) => r.method == 'POST');
    expect(jsonDecode(backend.bodies[sent]), {
      'grade': 85.5,
      'remarks': 'Well done',
    });

    await tester.tapText('Back to homeworks');
    await tester.pumpAndSettle();
    expect(find.text('Homework new'), findsNothing, reason: 'it is corrected');
    expect(backend.count('GET allocations/my'), 2, reason: 'Home counts again');
  });

  testWidgets('changes a grade', (tester) async {
    await openList(tester);
    await tester.tapText('Corrected');
    await tester.pumpAndSettle();
    await tester.tapText('View');
    await tester.pumpAndSettle();
    expect(find.text('Good work'), findsOneWidget);
    await tester.tapText('Change evaluation');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, '72.5'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Good work'), findsOneWidget);
  });

  testWidgets('can be loaded again', (tester) async {
    backend.answers[_homework] = (500, null);
    await openList(tester);
    expect(find.text('The homeworks could not be loaded'), findsOneWidget);
    backend.answers[_homework] = (200, <Object?>[]);
    await tester.tapText('Try again');
    await tester.pumpAndSettle();
    expect(find.text('No homeworks yet'), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.useSmallPhone();
    await openList(tester);
    expect(tester.takeException(), isNull);
    for (final button in ['Evaluate', 'Evaluate', 'Submit']) {
      await tester.tapText(button);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: button);
    }
  });
}
