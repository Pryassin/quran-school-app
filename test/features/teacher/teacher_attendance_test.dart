import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_school_app/core/utils/date_format.dart';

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
}
