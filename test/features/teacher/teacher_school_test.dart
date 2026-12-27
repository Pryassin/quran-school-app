import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_school_app/features/teacher/presentation/widgets/home_menu_card.dart';
import 'package:quran_school_app/shared/widgets/card_list_skeleton.dart';
import 'package:quran_school_app/shared/widgets/day_lessons_card.dart';
import 'package:quran_school_app/shared/widgets/group_skeleton.dart';
import 'package:quran_school_app/shared/widgets/person_tile.dart';
import 'package:quran_school_app/shared/widgets/photo_card.dart';

import '../../support/app_tester.dart';
import '../../support/fake_backend.dart';
import '../../support/teacher_data.dart';

const _groups = 'GET allocations/my';
const _lessons = 'GET lessons/my';

Map<String, Object?> _lesson(int day, String group) => {
  'id': '$group $day',
  'day': day,
  'startTime': '08:00:00',
  'endTime': '09:30:00',
  'className': group,
  'subjectName': 'Tajweed',
  'teacherName': 'Dr. Mohamed Abdelli',
};

void main() {
  late FakeBackend backend;
  late ProviderContainer container;

  setUp(() async {
    backend = FakeBackend();
    container = await logInTeacher(backend);
    backend.answers[_groups] = (
      200,
      [
        teacherGroup('Class A', 'Quran', homeworkToGrade: 1),
        teacherGroup('Class A', 'Tajweed', homeworkToGrade: 3),
        teacherGroup('Class B', 'Tajweed'),
      ],
    );
  });

  testWidgets('Home counts the homework of every group', (tester) async {
    await tester.openApp(container);
    expect(find.textContaining('4 new', findRichText: true), findsOneWidget);
    expect(find.text('You have 4 homeworks waiting for you'), findsOneWidget);
    expect(find.byType(HomeMenuCard), findsNWidgets(4));

    await tester.tapText('Check Now');
    await tester.pumpAndSettle();
    expect(find.text('My Groups'), findsOneWidget);
    expect(find.byType(PhotoCard), findsNWidgets(3));
  });

  testWidgets('Home still works when the groups fail', (tester) async {
    backend.answers[_groups] = (500, null);
    await tester.openApp(container);
    expect(find.text('Your homeworks could not be loaded'), findsOneWidget);
    expect(find.byType(HomeMenuCard), findsNWidgets(4));

    backend.answers[_groups] = (200, <Object?>[]);
    await tester.tapText('Try again');
    await tester.pumpAndSettle();
    expect(find.textContaining('No new', findRichText: true), findsOneWidget);
    await tester.tapText('Your\nHomeworks');
    await tester.pumpAndSettle();
    expect(find.text('No groups found'), findsOneWidget);
  });

  testWidgets('Groups shows each module once', (tester) async {
    await tester.openApp(container);
    await tester.tapText('Your\nGroups');
    await tester.pumpAndSettle();
    expect(find.byType(GroupSkeleton), findsNothing);
    expect(find.byType(CardListSkeleton), findsNothing);
    expect(find.text('Dr. Mohamed Abdelli'), findsOneWidget);
    expect(find.byType(PersonTile), findsNWidgets(3));
    // One module line, and one line for each of its two groups.
    expect(find.text('Tajweed'), findsNWidgets(3));
  });

  testWidgets('Schedule shows the groups in one card', (tester) async {
    final today = DateTime.now().weekday % 7;
    backend.answers[_lessons] = (
      200,
      [
        _lesson(today, 'Class A'),
        _lesson(today, 'Class B'),
        _lesson((today + 1) % 7, 'Class C'),
      ],
    );
    await tester.openApp(container);
    await tester.tapText('Your\nSchedule');
    await tester.pumpAndSettle();
    expect(find.byType(DayLessonsCard), findsOneWidget);
    expect(find.text('Dr. Mohamed Abdelli'), findsOneWidget);
    expect(find.text('2 Classes'), findsOneWidget);
    expect(find.text('Class A'), findsOneWidget);
    expect(find.text('Class B'), findsOneWidget);
    expect(find.text('Class C'), findsNothing);
  });

  testWidgets('Profile is the one of a teacher', (tester) async {
    await tester.openApp(container);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Teacher ID'), findsOneWidget);
    expect(find.text('teacher1'), findsOneWidget);
    await tester.tap(find.byTooltip('Edit personal information'));
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Teacher ID'), findsOneWidget);
  });

  testWidgets('every screen fits a small phone with large text', (
    tester,
  ) async {
    tester.useSmallPhone();
    backend.answers[_lessons] = (
      200,
      [
        for (var day = 0; day < 7; day++)
          _lesson(day, 'A long name of a class'),
      ],
    );
    await tester.openApp(container);
    expect(tester.takeException(), isNull);
    for (final tile in [
      'Your\nHomeworks',
      'Your\nAttendance',
      'Your\nGroups',
      'Your\nSchedule',
    ]) {
      await tester.tapText(tile);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: tile);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
    }
  });
}
