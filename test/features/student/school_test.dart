import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_school_app/core/utils/date_format.dart';
import 'package:quran_school_app/core/widgets/app_news_card.dart';
import 'package:quran_school_app/features/auth/presentation/login_screen.dart';
import 'package:quran_school_app/features/student/presentation/student_enrollments_screen.dart';
import 'package:quran_school_app/features/student/presentation/widgets/article_view.dart';
import 'package:quran_school_app/features/student/presentation/widgets/day_lessons_card.dart';
import 'package:quran_school_app/features/student/presentation/widgets/enrollments_skeleton.dart';
import 'package:quran_school_app/features/student/presentation/widgets/group_skeleton.dart';
import 'package:quran_school_app/features/student/presentation/widgets/schedule_skeleton.dart';
import 'package:quran_school_app/features/student/presentation/widgets/teacher_tile.dart';
import 'package:quran_school_app/shared/models/lesson.dart';

import '../../support/app_tester.dart';
import '../../support/fake_backend.dart';

const _classes = 'GET classes/my';
const _lessons = 'GET lessons/my';
const _news = 'GET news';

Map<String, Object?> _class(String name, List<String> subjects) => {
  'id': name,
  'name': name,
  'courses': [
    for (final subject in subjects)
      {
        'id': '$name $subject',
        'subjectName': subject,
        'description': 'About $subject',
        'teacherName': 'Teacher of $subject',
      },
  ],
};

/// [day] is 0 for Sunday to 6 for Saturday, as in the backend.
Map<String, Object?> _lesson(int day, {String group = 'Class A'}) => {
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
    container = await logInStudent(backend);
  });

  group('Enrollments', () {
    testWidgets('opens a course and goes back', (tester) async {
      backend.answers[_classes] = (
        200,
        [
          _class('Class A', ['Arabic', 'Tajweed']),
          _class('Class B', ['Fiqh']),
        ],
      );
      await tester.openApp(container);
      expect(backend.count(_classes), 0, reason: 'Home does not load it');
      await tester.tapText('See Now');
      expect(find.byType(EnrollmentsSkeleton), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(CourseCard), findsNWidgets(3));

      await tester.tapText('Tajweed');
      await tester.pumpAndSettle();
      expect(find.text('Course details'), findsOneWidget);
      expect(find.text('About Tajweed'), findsOneWidget);
      expect(find.text('Teacher of Tajweed'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('My enrollments'), findsOneWidget);
    });

    testWidgets('has an empty and an error state', (tester) async {
      backend.answers[_classes] = (500, null);
      await tester.openApp(container);
      await tester.tapText('See Now');
      await tester.pumpAndSettle();
      expect(find.text('Your enrollments could not be loaded'), findsOneWidget);
      backend.answers[_classes] = (200, [_class('Class A', [])]);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('No enrolled courses'), findsOneWidget);
    });
  });

  group('Group', () {
    testWidgets('shows the student and the teachers', (tester) async {
      backend.answers[_classes] = (
        200,
        [
          _class('Class A', ['Arabic', 'Tajweed']),
        ],
      );
      await tester.openApp(container);
      await tester.tapText('Your\nGroup');
      expect(find.byType(GroupSkeleton), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Class A'), findsOneWidget);
      expect(find.text('Amine Sample'), findsOneWidget);
      expect(find.byType(TeacherTile), findsNWidgets(2));
      expect(find.text('Teacher of Arabic'), findsOneWidget);
    });

    testWidgets('says when the student has none', (tester) async {
      backend.answers[_classes] = (200, <Object?>[]);
      await tester.openApp(container);
      await tester.tapText('Your\nGroup');
      await tester.pumpAndSettle();
      expect(find.text('No group yet'), findsOneWidget);
    });
  });

  group('Schedule', () {
    final now = DateTime.now();
    final today = now.weekday % 7;

    test('reads the day and the time', () {
      expect(Lesson.fromJson(_lesson(0)).weekday, DateTime.sunday);
      expect(Lesson.fromJson(_lesson(1)).weekday, DateTime.monday);
      expect(Lesson.fromJson(_lesson(6)).weekday, DateTime.saturday);
      expect(Lesson.fromJson(_lesson(6)).startTime, '08:00');
      expect(formatDay(DateTime(2025, 5, 4)), 'Sun, 4');
      expect(formatScheduleMonth(DateTime(2025, 5)), 'May - 2025');
    });

    testWidgets('shows the lessons of a day', (tester) async {
      backend.answers[_lessons] = (200, [_lesson(today)]);
      await tester.openApp(container);
      await tester.tapText('See\nSchedule');
      expect(find.byType(ScheduleSkeleton), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text(formatScheduleMonth(now)), findsOneWidget);
      expect(find.text(formatDay(now)), findsOneWidget);
      expect(find.text('Class A'), findsOneWidget);
      expect(find.text('1 Class'), findsOneWidget);
      expect(find.text('08:00\n09:30'), findsOneWidget);

      // A day next to today, in the same month.
      final other = DateTime(now.year, now.month, now.day + 1);
      final next = other.month == now.month
          ? other
          : DateTime(now.year, now.month, now.day - 1);
      await tester.tapText(formatDay(next));
      await tester.pumpAndSettle();
      expect(find.byType(LessonTile), findsNothing);
      expect(find.text('No classes'), findsOneWidget);
    });

    testWidgets('changes the month', (tester) async {
      backend.answers[_lessons] = (200, <Object?>[]);
      await tester.openApp(container);
      await tester.tapText('See\nSchedule');
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Next month'));
      await tester.pumpAndSettle();
      final next = DateTime(now.year, now.month + 1);
      expect(find.text(formatScheduleMonth(next)), findsOneWidget);
      expect(find.text(formatDay(next)), findsOneWidget);

      await tester.tap(find.byTooltip('Previous month'));
      await tester.pumpAndSettle();
      expect(find.text(formatDay(now)), findsOneWidget, reason: 'today again');
    });

    testWidgets('only shows the groups with lessons that day', (tester) async {
      backend.answers[_lessons] = (
        200,
        [_lesson(today), _lesson((today + 1) % 7, group: 'Class B')],
      );
      await tester.openApp(container);
      await tester.tapText('See\nSchedule');
      await tester.pumpAndSettle();
      expect(find.byType(DayLessonsCard), findsOneWidget);
      expect(find.text('Class B'), findsNothing);
    });
  });

  group('News', () {
    const item = {'id': '1', 'title': 'Join us', 'content': 'Online sessions'};

    testWidgets('opens from Home', (tester) async {
      backend.answers[_news] = (200, [item]);
      await tester.openApp(container);
      await tester.tapText('Join us');
      await tester.pumpAndSettle();
      expect(find.byType(ArticleView), findsOneWidget);
      expect(find.text('Online sessions'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(AppNewsCard), findsOneWidget);
    });

    testWidgets('still shows when its image fails', (tester) async {
      backend.answers[_news] = (
        200,
        [
          {...item, 'imageId': 'image'},
        ],
      );
      backend.answers['GET files/image'] = (404, null);
      await tester.openApp(container);
      expect(backend.count('GET files/image'), 1);
      expect(find.text('Join us'), findsOneWidget);
    });

    testWidgets('can be loaded again on Home', (tester) async {
      backend.answers[_news] = (500, null);
      await tester.openApp(container);
      backend.answers[_news] = (200, <Object?>[]);
      await tester.tapText('Try again');
      await tester.pumpAndSettle();
      expect(find.text('There is no news at this moment'), findsOneWidget);
    });
  });

  testWidgets('Profile shows the student and logs out', (tester) async {
    await tester.openApp(container);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Amine Sample'), findsOneWidget);
    expect(find.text('student1'), findsOneWidget);
    await tester.tapText('Language');
    expect(find.text('Language is coming soon'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));

    await tester.tapText('Log Out');
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('every screen fits a small phone with large text', (
    tester,
  ) async {
    tester.useSmallPhone();
    backend.answers[_classes] = (
      200,
      [
        _class('A long name of a class', ['A long name of a subject']),
      ],
    );
    backend.answers[_lessons] = (
      200,
      [for (var day = 0; day < 7; day++) _lesson(day)],
    );
    await tester.openApp(container);
    for (final (tile, type) in [
      ('Your\nGroup', TeacherTile),
      ('See\nSchedule', LessonTile),
      ('See Now', CourseCard),
    ]) {
      await tester.tapText(tile);
      await tester.pumpAndSettle();
      expect(find.byType(type), findsWidgets, reason: tile);
      expect(tester.takeException(), isNull, reason: tile);
      if (type != CourseCard) {
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
      }
    }
    await tester.tapText('A long name of a subject');
    await tester.pumpAndSettle();
    expect(find.byType(ArticleView), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Log Out'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
