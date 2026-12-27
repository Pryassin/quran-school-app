import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_tappable.dart';
import '../../../../core/widgets/app_wide_button.dart';
import '../../../../shared/models/homework_draft.dart';
import '../../data/student_assignments_repository.dart';

/// Layout shared by the "Submission" and "Preview" screens: a heading, the
/// written answer, [children], and a button at the bottom.
class HomeworkForm extends StatelessWidget {
  final String assignmentId;
  final WrittenAnswer answer;
  final List<Widget> children;
  final AppWideButton button;

  const HomeworkForm({
    super.key,
    required this.assignmentId,
    required this.answer,
    required this.children,
    required this.button,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Use this section to provide your written submission',
                  style: AppTypography.sectionTitle.copyWith(
                    color: AppColors.assignmentText,
                  ),
                ),
                const SizedBox(height: 16),
                _AnswerCard(
                  answer: answer,
                  onTap: () => context.push(
                    '/student/assignments/$assignmentId/submit/write',
                  ),
                ),
                ...children,
              ],
            ),
          ),
        ),
        // Keeps the button at the bottom when the content is short.
        SliverFillRemaining(
          hasScrollBody: false,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              // Figma: 32 px below. The button adds 4 px around itself.
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 28),
              child: button,
            ),
          ),
        ),
      ],
    );
  }
}

/// Figma: radius 12, padding 16, with a 24 px edit icon.
class _AnswerCard extends StatelessWidget {
  final WrittenAnswer answer;
  final VoidCallback onTap;

  const _AnswerCard({required this.answer, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(12));
    final title = answer.title.trim();
    final text = answer.text.trim().replaceAll(RegExp(r'\s+'), ' ');

    return AppTappable(
      onTap: onTap,
      borderRadius: radius,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppColors.assignmentCardBg,
          borderRadius: radius,
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: AppColors.heroCardBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    title.isEmpty ? 'Title' : title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.answerTitle,
                  ),
                  Text(
                    text.isEmpty ? 'Answer' : text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.cardBody.copyWith(
                      color: AppColors.cardText,
                      // Figma: 14 for the placeholder, 12 for the answer.
                      fontSize: text.isEmpty ? 14 : 12,
                      height: text.isEmpty ? 19 / 14 : 19 / 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            SvgPicture.asset(
              'assets/icons/edit.svg',
              width: 24,
              height: 24,
              semanticsLabel: 'Edit',
            ),
          ],
        ),
      ),
    );
  }
}

/// Runs [pick] and tells the student if the picker could not be opened.
Future<void> pickSafely(
  BuildContext context,
  Future<void> Function() pick,
) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await pick();
  } on Exception catch (error) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            error is HomeworkException
                ? homeworkErrorMessage(error)
                : 'Could not open the file. Try again.',
          ),
        ),
      );
  }
}

void showHomeworkMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

String homeworkErrorMessage(Object error) => switch (error is HomeworkException
    ? error.failure
    : null) {
  HomeworkFailure.noConnection =>
    "Can't connect. Check your internet and try again.",
  HomeworkFailure.alreadySent => 'This homework was already sent.',
  HomeworkFailure.pastDue => 'The deadline has passed.',
  HomeworkFailure.fileTooLarge => 'This file is too large. The limit is 10 MB.',
  HomeworkFailure.wrongFileType => 'Only PDF, JPG and PNG files can be sent.',
  HomeworkFailure.tooManyFiles => 'You can send up to 20 files.',
  HomeworkFailure.unknown || null => 'Could not send your homework. Try again.',
};

const emptyHomeworkMessage = 'Add an answer, a photo or a PDF first.';
