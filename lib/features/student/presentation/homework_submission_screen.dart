import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_screen_header.dart';
import '../../../core/widgets/app_tappable.dart';
import '../../../core/widgets/app_wide_button.dart';
import '../../../core/widgets/dashed_border.dart';
import '../providers/homework_draft_provider.dart';
import 'widgets/homework_form.dart';
import 'widgets/pending_assignment_view.dart';

/// First step of sending homework, from the Figma frame "HW Submission".
class HomeworkSubmissionScreen extends ConsumerWidget {
  final String assignmentId;

  const HomeworkSubmissionScreen({super.key, required this.assignmentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(homeworkDraftProvider(assignmentId));
    final notifier = ref.read(homeworkDraftProvider(assignmentId).notifier);
    final photoCount = draft.photos.length;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: PendingAssignmentView(
          assignmentId: assignmentId,
          header: AppScreenHeader(
            title: 'Submission',
            onBack: () => context.pop(),
          ),
          child: HomeworkForm(
            assignmentId: assignmentId,
            answer: draft.answer,
            button: AppWideButton(
              label: 'Continue',
              onPressed: () => draft.isEmpty
                  ? showHomeworkMessage(context, emptyHomeworkMessage)
                  : context.push(
                      '/student/assignments/$assignmentId/submit/preview',
                    ),
            ),
            children: [
              const SizedBox(height: 32),
              _UploadBox(
                label: switch (photoCount) {
                  0 => 'Upload IMG',
                  1 => '1 image added',
                  _ => '$photoCount images added',
                },
                buttonLabel: 'Choose image',
                onTap: () => pickSafely(context, notifier.addPhotos),
              ),
              const SizedBox(height: 32),
              _UploadBox(
                label: draft.pdf?.name ?? 'Upload PDF',
                buttonLabel: 'Choose a file',
                onTap: () => pickSafely(context, notifier.choosePdf),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Figma: 343 x 130 with a 24 px high button. The whole box can be tapped.
class _UploadBox extends StatelessWidget {
  final String label;
  final String buttonLabel;
  final VoidCallback onTap;

  const _UploadBox({
    required this.label,
    required this.buttonLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppTappable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: DashedBorder(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            children: [
              SvgPicture.asset(
                'assets/icons/document_upload.svg',
                width: 24,
                height: 24,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.uploadLabel,
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 24),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.navSelected,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  buttonLabel,
                  style: AppTypography.caption.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
