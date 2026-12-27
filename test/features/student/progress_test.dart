import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_school_app/features/student/presentation/student_home_screen.dart';
import 'package:quran_school_app/features/student/presentation/widgets/grade_card.dart';
import 'package:quran_school_app/features/student/presentation/widgets/progress_header.dart';
import 'package:quran_school_app/features/student/presentation/widgets/progress_skeleton.dart';

import '../../support/app_tester.dart';
import '../../support/fake_backend.dart';

Map<String, Object?> _assignment(
  String subject,
  Map<String, Object?>? submission,
) => {
  'id': '$subject $submission',
  'title': 'Homework of $subject',
  'dueDate': '2025-12-05',
  'subjectName': subject,
  'teacherName': 'Dr. Mohamed Abdelli',
  'submission': submission,
};

void main() {
  const request = 'GET assignments/my';
  late FakeBackend backend;
  late ProviderContainer container;

  setUp(() async {
    backend = FakeBackend();
    container = await logInStudent(backend);
  });

  Future<void> openProgress(WidgetTester tester) async {
    await tester.openApp(container);
    await tester.tapText('Your\nProgress');
  }

  testWidgets('shows the grades, their average and a filter', (tester) async {
    backend.answers[request] = (
      200,
      [
        _assignment('Arabic', {'grade': 70, 'remarks': 'Read more'}),
        _assignment('Tajweed', {'grade': 91, 'remarks': null}),
        _assignment('Fiqh', {'grade': null, 'remarks': null}),
        _assignment('Hadith', null),
      ],
    );
    await openProgress(tester);
    expect(find.byType(ProgressSkeleton), findsOneWidget);
    await tester.pumpAndSettle();

    expect(find.text("You're Doing Great"), findsOneWidget);
    expect(find.text('81%'), findsOneWidget, reason: '80.5 is rounded');
    expect(find.byType(GradeCard), findsNWidgets(2));
    expect(find.text('Read more'), findsOneWidget);
    expect(find.text('Feedback'), findsOneWidget, reason: 'only with remarks');
    expect(find.text('Fiqh'), findsNothing);

    // The first one is the chip, the second one is on the card.
    await tester.tap(find.text('Tajweed').first);
    await tester.pumpAndSettle();
    expect(find.byType(GradeCard), findsOneWidget);
    expect(find.text('Homework of Tajweed'), findsOneWidget);
    expect(find.text('81%'), findsOneWidget, reason: 'the average of all');

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(StudentHomeScreen), findsOneWidget);
  });

  testWidgets('does not praise a low average', (tester) async {
    backend.answers[request] = (
      200,
      [
        _assignment('Arabic', {'grade': 30, 'remarks': null}),
      ],
    );
    await openProgress(tester);
    await tester.pumpAndSettle();
    expect(find.text('Keep Going'), findsOneWidget);
  });

  testWidgets('says when there are no grades', (tester) async {
    backend.answers[request] = (200, [_assignment('Arabic', null)]);
    await openProgress(tester);
    await tester.pumpAndSettle();
    expect(find.text('There is no grades yet!'), findsOneWidget);
    expect(find.text('Ready to start the journey'), findsOneWidget);
  });

  testWidgets('can try again after an error', (tester) async {
    backend.answers[request] = (500, null);
    await openProgress(tester);
    await tester.pumpAndSettle();
    expect(find.text('Your progress could not be loaded'), findsOneWidget);
    backend.answers[request] = (200, <Object?>[]);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('There is no grades yet!'), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.useSmallPhone();
    backend.answers[request] = (
      200,
      [
        _assignment('A long subject name', {'grade': 100, 'remarks': 'Good'}),
      ],
    );
    await openProgress(tester);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ProgressHeader), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.byType(GradeCard), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
