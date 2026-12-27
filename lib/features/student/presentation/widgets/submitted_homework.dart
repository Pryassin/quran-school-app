import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/file_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_chevron.dart';
import '../../../../core/widgets/app_tappable.dart';
import '../../../../shared/models/homework_draft.dart';
import '../../../../shared/models/homework_submission.dart';
import 'answer_text_controller.dart';

/// What the student sent: the written answer, PDFs and photos. Not in Figma.
class SubmittedHomework extends StatelessWidget {
  final HomeworkSubmission submission;

  const SubmittedHomework({super.key, required this.submission});

  @override
  Widget build(BuildContext context) {
    final answer = submission.answer;
    final photos = [
      for (final file in submission.files)
        if (file.isImage) file,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          'Your homework:',
          style: AppTypography.cardMeta.copyWith(
            color: AppColors.assignmentText,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (answer.title.trim().isNotEmpty)
          Text(answer.title, style: AppTypography.answerTitle),
        if (answer.text.trim().isNotEmpty)
          Text.rich(
            TextSpan(children: buildAnswerSpans(answer.text, answer.styles)),
            textAlign: answer.align,
            style: AppTypography.cardBody.copyWith(
              color: AppColors.assignmentText,
            ),
          ),
        for (final file in submission.files)
          if (!file.isImage) _FileRow(file: file),
        if (photos.isNotEmpty)
          GridView.count(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final photo in photos)
                _Photo(key: ValueKey(photo.id), file: photo),
            ],
          ),
      ],
    );
  }
}

/// Opens the PDF when tapped.
class _FileRow extends StatelessWidget {
  final SubmittedFile file;

  const _FileRow({required this.file});

  @override
  Widget build(BuildContext context) {
    return AppTappable(
      onTap: () => context.push('/student/homework-pdf/${file.id}'),
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          spacing: 8,
          children: [
            SvgPicture.asset(
              'assets/icons/file_pdf.svg',
              width: 32,
              height: 32,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    file.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.cardBody.copyWith(
                      color: AppColors.assignmentText,
                    ),
                  ),
                  Text(
                    formatFileSize(file.sizeInBytes),
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
            const AppChevron(color: AppColors.primaryGreen),
          ],
        ),
      ),
    );
  }
}

class _Photo extends ConsumerWidget {
  final SubmittedFile file;

  const _Photo({super.key, required this.file});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = ref.watch(fileProvider(file.id));
    const failed = Center(
      child: Icon(
        Icons.refresh,
        color: AppColors.textMuted,
        semanticLabel: 'Load photo again',
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ColoredBox(
        color: AppColors.skeletonLight,
        child: switch (photo) {
          AsyncValue(value: final bytes?) => Image.memory(
            bytes,
            fit: BoxFit.cover,
            cacheWidth: 400,
            semanticLabel: 'Homework photo',
            errorBuilder: (_, _, _) => const SizedBox.expand(),
          ),
          AsyncValue(isLoading: true) => const SizedBox.expand(),
          _ => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => ref.invalidate(fileProvider(file.id)),
            child: failed,
          ),
        },
      ),
    );
  }
}
