import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_school_app/app.dart';
import 'package:quran_school_app/core/utils/date_format.dart';
import 'package:quran_school_app/features/student/presentation/student_home_screen.dart';
import 'package:quran_school_app/features/student/presentation/widgets/absence_card.dart';
import 'package:quran_school_app/features/student/presentation/widgets/attendance_skeleton.dart';
import 'package:quran_school_app/features/student/providers/student_attendance_provider.dart';

import '../../support/fake_backend.dart';

const _present = 0;
const _absent = 1;

Map<String, Object?> _record(DateTime date, int status, {String? subject}) => {
  'id': '$date $subject',
  'date': date.toIso8601String().substring(0, 10),
  'teacherName': 'Dr. Mohamed Abdelli',
  'subjectName': subject ?? 'Tajweed',
  'status': status,
};

void main() {
  const request = 'GET attendance/my';
  late FakeBackend backend;
  late ProviderContainer container;

  setUp(() async {
    backend = FakeBackend();
    container = await logInStudent(backend);
  });

  Future<void> openAttendance(WidgetTester tester) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AssahabaApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(backend.count(request), 0, reason: 'Home does not load it');
    final tile = find.text('Your\nAttendance');
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pump();
    await tester.pump();
  }

  test('formats dates', () {
    expect(formatDate(DateTime(2025, 12, 5)), '05-12-2025');
    expect(formatMonth(DateTime(2025, 1, 31)), 'Jan 2025');
    expect(formatMonth(DateTime(2025, 12)), 'Dec 2025');
  });

  test('keeps only the missed classes', () async {
    backend.answers[request] = (
      200,
      [
        _record(DateTime(2025, 11, 27), _absent, subject: 'Arabic'),
        _record(DateTime(2025, 11, 26), _present),
      ],
    );
    final absences = await container.read(studentAbsencesProvider.future);
    expect(absences.single.subjectName, 'Arabic');
    expect(absences.single.teacherName, 'Dr. Mohamed Abdelli');
    expect(absences.single.date, DateTime(2025, 11, 27));
  });

  testWidgets('groups absences by month and goes back Home', (tester) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    backend.answers[request] = (
      200,
      [
        _record(today, _absent),
        _record(DateTime(2025, 11, 27), _absent),
        _record(DateTime(2025, 10, 27), _absent, subject: 'Arabic'),
        _record(DateTime(2025, 10, 20), _absent),
      ],
    );
    await openAttendance(tester);
    expect(find.byType(AttendanceSkeleton), findsOneWidget);
    await tester.pumpAndSettle();

    expect(find.text('My Attendance'), findsOneWidget);
    expect(find.byType(AbsenceCard), findsNWidgets(4));
    expect(find.text('Absent'), findsNWidgets(4));
    expect(find.text('Dr. Mohamed Abdelli'), findsNWidgets(4));
    expect(find.text('Arabic'), findsOneWidget);
    expect(find.text('27-10-2025'), findsOneWidget);
    expect(find.text('Nov 2025'), findsOneWidget);
    expect(find.text('Oct 2025'), findsOneWidget);
    expect(find.text(formatMonth(today)), findsNothing);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(StudentHomeScreen), findsOneWidget);
    expect(find.byType(AbsenceCard), findsNothing);
  });

  testWidgets('congratulates a student who missed nothing', (tester) async {
    backend.answers[request] = (
      200,
      [_record(DateTime(2025, 11, 27), _present)],
    );
    await openAttendance(tester);
    await tester.pumpAndSettle();
    expect(find.text('No absent marked!'), findsOneWidget);
  });

  testWidgets('can try again after an error', (tester) async {
    backend.answers[request] = (500, null);
    await openAttendance(tester);
    await tester.pumpAndSettle();
    expect(find.text('Your attendance could not be loaded'), findsOneWidget);

    backend.answers[request] = (
      200,
      [_record(DateTime(2025, 11, 27), _absent)],
    );
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(AbsenceCard), findsOneWidget);
  });

  testWidgets('keeps the list when a refresh fails', (tester) async {
    backend.answers[request] = (
      200,
      [_record(DateTime(2025, 11, 27), _absent)],
    );
    await openAttendance(tester);
    await tester.pumpAndSettle();
    backend.answers[request] = (500, null);
    await tester.fling(find.byType(AbsenceCard), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(backend.count(request), 2);
    expect(find.text('Could not refresh. Try again.'), findsOneWidget);
    expect(find.byType(AbsenceCard), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    backend.answers[request] = (
      200,
      [
        _record(
          DateTime(2025, 11, 27),
          _absent,
          subject: 'A long subject name',
        ),
      ],
    );
    await openAttendance(tester);
    await tester.pumpAndSettle();
    expect(find.byType(AbsenceCard), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
