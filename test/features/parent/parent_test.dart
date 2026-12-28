import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_school_app/features/parent/presentation/parent_home_screen.dart';
import 'package:quran_school_app/features/parent/providers/parent_provider.dart';
import 'package:quran_school_app/features/auth/providers/session_provider.dart';
import 'package:quran_school_app/shared/models/child.dart';
import 'package:quran_school_app/shared/widgets/assignment_card.dart';
import 'package:quran_school_app/shared/widgets/attendance_card.dart';
import 'package:quran_school_app/shared/widgets/attendance_totals.dart';
import 'package:quran_school_app/shared/widgets/grade_card.dart';

import '../../support/app_tester.dart';
import '../../support/fake_backend.dart';

const _children = 'GET parents/children';
const _amineWork = 'GET parents/children/amine/assignments';
const _amineClasses = 'GET parents/children/amine/attendance';
const _saraWork = 'GET parents/children/sara/assignments';
const _saraClasses = 'GET parents/children/sara/attendance';

Map<String, Object?> _child(String id, String fullName) => {
  'id': id,
  'username': id,
  'fullName': fullName,
  'role': 'Student',
};

final _amine = _child('amine', 'Amine Bensalem');
final _sara = _child('sara', 'Sara Bensalem');

Map<String, Object?> _assignment(
  String title, {
  int dueIn = 7,
  Map<String, Object?>? submission,
}) => {
  'id': title,
  'title': title,
  'description': 'Read the lesson.',
  'dueDate': DateTime.now()
      .toUtc()
      .add(Duration(days: dueIn))
      .toIso8601String()
      .substring(0, 10),
  'subjectName': 'Tajweed',
  'teacherName': 'Dr. Mohamed Abdelli',
  'submission': submission,
};

Map<String, Object?> _class(String date, int status) => {
  'id': date,
  'date': date,
  'teacherName': 'Dr. Mohamed Abdelli',
  'subjectName': 'Tajweed',
  'status': status,
};

void main() {
  late FakeBackend backend;
  late ProviderContainer container;

  setUp(() async {
    backend = FakeBackend();
    container = await logInParent(backend);
    backend.answers.addAll({
      _children: (200, [_amine, _sara]),
      _amineWork: (
        200,
        [
          _assignment('Open work'),
          _assignment('Late work', dueIn: -1),
          _assignment('Sent work', submission: {'answerText': 'My answer'}),
          _assignment(
            'Graded work',
            submission: {
              'answerText': 'My answer',
              'grade': 91,
              'remarks': 'Very good',
            },
          ),
        ],
      ),
      _amineClasses: (200, [_class('2025-11-27', 0), _class('2025-11-20', 1)]),
      _saraWork: (200, [_assignment('Work of Sara')]),
      _saraClasses: (200, const <Object?>[]),
    });
  });

  Future<void> tapAndWait(WidgetTester tester, String text) async {
    await tester.tapText(text);
    await tester.pumpAndSettle();
  }

  test('gives children with the same first name a different label', () {
    const children = [
      Child(id: '1', username: 'a1', fullName: 'Amine Bensalem'),
      Child(id: '2', username: 'a2', fullName: 'Amine Kaddour'),
      Child(id: '3', username: 's1', fullName: 'Sara Kaddour'),
      Child(id: '4', username: 'y1', fullName: 'Yanis Kaddour'),
      Child(id: '5', username: 'y2', fullName: 'Yanis Kaddour'),
    ];
    expect(Child.shortNames(children).values, [
      'Amine Bensalem',
      'Amine Kaddour',
      'Sara',
      'Yanis Kaddour (y1)',
      'Yanis Kaddour (y2)',
    ]);
  });

  testWidgets('counts only the homework that can still be sent', (
    tester,
  ) async {
    await tester.openApp(container);
    expect(find.text('Amine Bensalem'), findsOneWidget);
    expect(find.text('Amine still has 1 homework to send'), findsOneWidget);
    expect(find.text("Amine's\nProgress"), findsOneWidget);
  });

  testWidgets('uses the chosen child on every tab', (tester) async {
    await tester.openApp(container);
    expect(backend.count(_saraWork), 0);
    await tapAndWait(tester, 'Sara');
    expect(find.text('Sara Bensalem'), findsOneWidget);

    // Tapping the chosen child again keeps it.
    await tapAndWait(tester, 'Sara');
    expect(find.text('Sara Bensalem'), findsOneWidget);

    await tapAndWait(tester, "Sara's\nAttendance");
    expect(find.text("Sara's Attendance"), findsOneWidget);
    expect(find.text('No attendance yet'), findsOneWidget);
    await tapAndWait(tester, 'Assignments');
    expect(find.text("Sara's Assignments"), findsOneWidget);
    expect(find.text('Work of Sara'), findsOneWidget);
    expect(find.text('Open work'), findsNothing);
  });

  testWidgets('leaves an open assignment when the child changes', (
    tester,
  ) async {
    await tester.openApp(container);
    await tapAndWait(tester, 'Assignments');
    await tapAndWait(tester, 'Open work');
    expect(find.text('Assignment Details'), findsOneWidget);
    await tapAndWait(tester, 'Home');
    await tapAndWait(tester, 'Sara');
    await tapAndWait(tester, 'Assignments');
    expect(find.text("Sara's Assignments"), findsOneWidget);
    expect(find.text('Assignment not found'), findsNothing);
  });

  testWidgets('hides the choice with one child', (tester) async {
    backend.answers[_children] = (200, [_amine]);
    await tester.openApp(container);
    expect(find.text('My Children'), findsNothing);
    expect(find.text('Amine'), findsNothing);
    expect(find.text('Amine Bensalem'), findsOneWidget);
  });

  testWidgets('shows how far each homework is', (tester) async {
    await tester.openApp(container);
    await tapAndWait(tester, 'Check Now');
    expect(find.text('Not sent'), findsOneWidget);
    expect(find.text('Overdue'), findsOneWidget);
    await tapAndWait(tester, 'Submitted');
    expect(find.byType(AssignmentCard), findsNWidgets(2));
    expect(find.text('Sent'), findsOneWidget);
    expect(find.text('Graded'), findsOneWidget);
  });

  testWidgets('can read an assignment but not send it', (tester) async {
    await tester.openApp(container);
    await tapAndWait(tester, 'Check Now');
    await tapAndWait(tester, 'Open work');
    expect(find.text('Next'), findsNothing);
    expect(find.textContaining('deadline'), findsNothing);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await tapAndWait(tester, 'Submitted');
    await tapAndWait(tester, 'Graded work');
    expect(find.text("Amine's homework:"), findsOneWidget);
    expect(find.text('91/100'), findsOneWidget);
    expect(find.text('Very good'), findsOneWidget);
  });

  testWidgets('shows the grades and their average', (tester) async {
    await tester.openApp(container);
    await tapAndWait(tester, "Amine's\nProgress");
    expect(find.text('Amine is Doing Great'), findsOneWidget);
    expect(find.byType(GradeCard), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(ParentHomeScreen), findsOneWidget);
  });

  testWidgets('shows every class with the totals', (tester) async {
    await tester.openApp(container);
    await tapAndWait(tester, "Amine's\nAttendance");
    expect(find.byType(AttendanceCard), findsNWidgets(2));
    // In the totals and on one card each.
    expect(find.text('Present'), findsNWidgets(2));
    expect(find.text('Absent'), findsNWidgets(2));
    expect(
      find.descendant(
        of: find.byType(AttendanceTotals),
        matching: find.text('02'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('says when no child is linked', (tester) async {
    backend.answers[_children] = (200, const <Object?>[]);
    await tester.openApp(container);
    expect(find.text('No children found'), findsOneWidget);
    await tapAndWait(tester, 'Assignments');
    expect(find.text('No children found'), findsOneWidget);
    await tapAndWait(tester, 'Profile');
    expect(
      find.text("The admin didn't link your children yet"),
      findsOneWidget,
    );
  });

  testWidgets('can load the children again after an error', (tester) async {
    backend.answers[_children] = (500, null);
    await tester.openApp(container);
    expect(find.text('Your children could not be loaded'), findsOneWidget);
    backend.answers[_children] = (200, [_amine]);
    await tapAndWait(tester, 'Try again');
    expect(find.text('Amine Bensalem'), findsOneWidget);
  });

  testWidgets('can load the attendance again after an error', (tester) async {
    backend.answers[_amineClasses] = (500, null);
    await tester.openApp(container);
    await tapAndWait(tester, "Amine's\nAttendance");
    expect(find.text('The attendance could not be loaded'), findsOneWidget);
    backend.answers[_amineClasses] = (200, [_class('2025-11-27', 1)]);
    await tapAndWait(tester, 'Try again');
    expect(find.byType(AttendanceCard), findsOneWidget);
  });

  testWidgets('lists the children on the profile', (tester) async {
    await tester.openApp(container);
    await tapAndWait(tester, 'Profile');
    expect(find.text('Amine Bensalem'), findsOneWidget);
    expect(find.text('Sara Bensalem'), findsOneWidget);
    expect(find.text('Parent ID'), findsOneWidget);
  });

  testWidgets('can ask to delete the account', (tester) async {
    const request = 'POST profile/deletion-request';
    backend.answers[request] = (200, null);
    await tester.openApp(container);
    await tapAndWait(tester, 'Profile');
    await tapAndWait(tester, 'Delete Account');
    expect(find.textContaining('follow your children'), findsOneWidget);
    await tapAndWait(tester, 'Send request');
    expect(backend.count(request), 1);
  });

  testWidgets('opens the news', (tester) async {
    backend.answers['GET news'] = (
      200,
      [
        {'id': 'n1', 'title': 'Ramadan program', 'content': 'Every evening.'},
      ],
    );
    await tester.openApp(container);
    await tapAndWait(tester, 'Ramadan program');
    expect(find.text('Every evening.'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(ParentHomeScreen), findsOneWidget);
  });

  testWidgets('forgets the chosen child after a logout', (tester) async {
    await tester.openApp(container);
    await tapAndWait(tester, 'Sara');
    expect(container.read(chosenChildIdProvider), 'sara');
    await container.read(sessionProvider.notifier).logout();
    await tester.pumpAndSettle();
    expect(container.read(chosenChildIdProvider), isNull);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.useSmallPhone();
    await tester.openApp(container);
    expect(tester.takeException(), isNull);
    await tapAndWait(tester, "Amine's\nAttendance");
    expect(tester.takeException(), isNull);
    await tapAndWait(tester, 'Home');
    await tapAndWait(tester, "Amine's\nProgress");
    expect(tester.takeException(), isNull);
    await tapAndWait(tester, 'Assignments');
    expect(find.byType(AssignmentCard), findsWidgets);
    expect(tester.takeException(), isNull);
    await tapAndWait(tester, 'Profile');
    expect(tester.takeException(), isNull);
  });
}
