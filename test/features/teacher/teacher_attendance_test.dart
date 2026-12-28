import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_school_app/core/utils/date_format.dart';
import 'package:quran_school_app/shared/widgets/attendance_totals.dart';

import '../../support/app_tester.dart';
import '../../support/fake_backend.dart';
import '../../support/teacher_data.dart';

const _list = 'GET attendance/group/Class A Tajweed';
const _mark = 'POST attendance/mark';

Map<String, Object?> _day(DateTime date, {required Set<String> absent}) => {
  'id': 'd1',
  'date': formatApiDate(date),
  'records': [
    for (final name in ['Amine Sample', 'Sara Sample'])
      {
        'studentId': name,
        'studentName': name,
        'status': absent.contains(name) ? 1 : 0,
      },
  ],
};

void main() {
  final today = DateTime.now();
  late FakeBackend backend;
  late ProviderContainer container;

  setUp(() async {
    backend = FakeBackend();
    container = await logInTeacher(backend);
    backend.answers['GET allocations/my'] = (
      200,
      [teacherGroup('Class A', 'Tajweed')],
    );
    backend.answers[_list] = (200, <Object?>[]);
  });

  Future<void> openAttendance(WidgetTester tester) async {
    await tester.openApp(container);
    await tester.tapText('Your\nAttendance');
    await tester.pumpAndSettle();
    await tester.tapText('Class A');
    await tester.pumpAndSettle();
  }

  Map<String, dynamic> lastMark() => jsonDecode(
    backend.bodies[backend.requests.lastIndexWhere(
      (request) => request.method == 'POST',
    )],
  ) as Map<String, dynamic>;

  testWidgets('marks the absent students, then corrects them', (tester) async {
    await openAttendance(tester);
    expect(find.text(formatLongDate(today)), findsOneWidget);
    await tester.tapText('Sara Sample');
    await tester.tapText('Amine Sample');
    // Tapping again takes it back.
    await tester.tapText('Amine Sample');
    await tester.pumpAndSettle();
    expect(find.text('Absent'), findsOneWidget);

    await tester.tapText('Confirm');
    await tester.pumpAndSettle();
    expect(
      find.text('If you tap yes, 1 student will be marked absent.'),
      findsOneWidget,
    );
    await tester.tapText('No, Cancel');
    await tester.pumpAndSettle();
    expect(backend.count(_mark), 0);

    backend.answers[_mark] = (500, null);
    await tester.tapText('Confirm');
    await tester.pumpAndSettle();
    await tester.tapText('Yes');
    await tester.pumpAndSettle();
    expect(
      find.text('Could not save the attendance. Try again.'),
      findsOneWidget,
    );

    backend.answers[_mark] = (200, 'd1');
    backend.answers[_list] = (
      200,
      [
        _day(today, absent: {'Sara Sample'}),
      ],
    );
    await tester.tapText('Confirm');
    await tester.pumpAndSettle();
    await tester.tapText('Yes');
    await tester.pumpAndSettle();
    expect(lastMark(), {
      'allocationId': 'Class A Tajweed',
      'date': formatApiDate(today),
      'records': [
        {'studentId': 'Amine Sample', 'status': 0},
        {'studentId': 'Sara Sample', 'status': 1},
      ],
    });
    expect(find.text('02'), findsOneWidget);
    // The boxes do not fill the space below a short list.
    expect(tester.getSize(find.byType(AttendanceTotals)).height, lessThan(80));
    expect(find.text('01'), findsNWidgets(2));
    expect(find.text('Confirm'), findsNothing);

    await tester.tapText('Change attendance');
    await tester.pumpAndSettle();
    await tester.tapText('Sara Sample');
    await tester.tapText('Confirm');
    await tester.pumpAndSettle();
    expect(
      find.text('If you tap yes, every student will be marked present.'),
      findsOneWidget,
    );
    backend.answers[_list] = (200, [_day(today, absent: {})]);
    await tester.tapText('Yes');
    await tester.pumpAndSettle();
    expect((lastMark()['records'] as List).map((item) => item['status']), [
      0,
      0,
    ]);
    expect(find.text('00'), findsOneWidget);
  });

  testWidgets('says that it is saved when loading again fails', (tester) async {
    await openAttendance(tester);
    backend.answers[_mark] = (200, 'd1');
    backend.answers[_list] = (500, null);
    await tester.tapText('Confirm');
    await tester.pumpAndSettle();
    await tester.tapText('Yes');
    await tester.pumpAndSettle();
    expect(
      find.text('Saved, but the list could not be loaded again.'),
      findsOneWidget,
    );
    expect(find.text('Confirm'), findsOneWidget);
  });

  testWidgets('shows a past day', (tester) async {
    final past = DateTime(today.year, today.month - 1, 15);
    backend.answers[_list] = (
      200,
      [
        _day(past, absent: {'Amine Sample', 'Sara Sample'}),
      ],
    );
    await openAttendance(tester);
    expect(find.text('Confirm'), findsOneWidget, reason: 'today is not marked');
    await tester.tapText(formatLongDate(today));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    await tester.tapText('15');
    await tester.tap(find.text('Confirm').last);
    await tester.pumpAndSettle();
    expect(find.text(formatLongDate(past)), findsOneWidget);
    expect(find.text('Change attendance'), findsOneWidget);
    expect(find.text('02'), findsNWidgets(2));
  });

  testWidgets('says that a group is empty, and loads again', (tester) async {
    backend.answers['GET allocations/my'] = (
      200,
      [teacherGroup('Class A', 'Tajweed', students: [])],
    );
    backend.answers[_list] = (500, null);
    await openAttendance(tester);
    expect(find.text('The attendance could not be loaded'), findsOneWidget);
    backend.answers[_list] = (200, <Object?>[]);
    await tester.tapText('Try again');
    await tester.pumpAndSettle();
    expect(find.text('No student list'), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.useSmallPhone();
    backend.answers[_list] = (
      200,
      [
        _day(today, absent: {'Sara Sample'}),
      ],
    );
    await openAttendance(tester);
    expect(tester.takeException(), isNull);
    await tester.tapText('Change attendance');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    backend.answers[_mark] = (500, null);
    await tester.tapText('Confirm');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tapText('Yes');
    await tester.pumpAndSettle();
    expect(
      find.text('Could not save the attendance. Try again.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  group('a class with several subjects', () {
    const arabic = 'GET attendance/group/Class A Arabic';
    const quran = 'GET attendance/group/Class A Quran';

    setUp(() {
      backend.answers['GET allocations/my'] = (
        200,
        [
          teacherGroup('Class A', 'Tajweed'),
          teacherGroup('Class A', 'Arabic'),
          teacherGroup('Class A', 'Quran'),
          teacherGroup('Class B', 'Quran'),
        ],
      );
      backend.answers[arabic] = (200, <Object?>[]);
      backend.answers[quran] = (200, <Object?>[]);
      backend.answers[_mark] = (200, 'd1');
    });

    /// Marks Sara as absent in Tajweed.
    Future<void> markTajweed(WidgetTester tester) async {
      await tester.openApp(container);
      await tester.tapText('Your\nAttendance');
      await tester.pumpAndSettle();
      await tester.tapText('Tajweed');
      await tester.pumpAndSettle();
      // Below the visible part on a small phone.
      await tester.scrollUntilVisible(
        find.text('Sara Sample'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tapText('Sara Sample');
      await tester.tapText('Confirm');
      await tester.pumpAndSettle();
      backend.answers[_list] = (
        200,
        [
          _day(today, absent: {'Sara Sample'}),
        ],
      );
      await tester.tapText('Yes');
      await tester.pumpAndSettle();
    }

    testWidgets('gets the same attendance for the chosen ones', (tester) async {
      await markTajweed(tester);
      expect(find.byType(CheckboxListTile), findsNWidgets(2));
      await tester.tapText('Quran');
      await tester.pumpAndSettle();
      await tester.tapText('Save');
      await tester.pumpAndSettle();
      expect(backend.count(_mark), 2);
      expect(lastMark(), {
        'allocationId': 'Class A Arabic',
        'date': formatApiDate(today),
        'records': [
          {'studentId': 'Amine Sample', 'status': 0},
          {'studentId': 'Sara Sample', 'status': 1},
        ],
      });
      expect(find.text('Also saved for Arabic'), findsOneWidget);
    });

    testWidgets('can be marked one by one', (tester) async {
      await markTajweed(tester);
      await tester.tapText('No, only Tajweed');
      await tester.pumpAndSettle();
      expect(backend.count(_mark), 1);
      expect(find.text('Change attendance'), findsOneWidget);
    });

    testWidgets('keeps what was marked or could not be checked', (
      tester,
    ) async {
      backend.answers[arabic] = (200, [_day(today, absent: {})]);
      backend.answers[quran] = (500, null);
      await markTajweed(tester);
      expect(find.byType(CheckboxListTile), findsNothing);
      expect(backend.count(_mark), 1);
      expect(find.text('Change attendance'), findsOneWidget);
    });

    testWidgets('says which one was not saved', (tester) async {
      await markTajweed(tester);
      backend.answers[_mark] = (500, null);
      await tester.tapText('Save');
      await tester.pumpAndSettle();
      expect(backend.count(_mark), 3);
      expect(
        find.text('Not saved for Arabic, Quran. Open that group to try again.'),
        findsOneWidget,
      );
    });

    testWidgets('fits a small phone with large text', (tester) async {
      tester.useSmallPhone();
      await markTajweed(tester);
      expect(find.byType(CheckboxListTile), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });
  });
}
