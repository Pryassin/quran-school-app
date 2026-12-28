import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/l10n/app_language.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_tappable.dart';
import '../../core/widgets/dashed_border.dart';
import '../models/homework_draft.dart';
import '../providers/homework_draft_provider.dart';
import 'pick_safely.dart';

/// Adds photos to a draft.
class PhotoUploadBox extends ConsumerWidget {
  final String draftId;

  const PhotoUploadBox({super.key, required this.draftId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(homeworkDraftProvider(draftId));
    final notifier = ref.read(homeworkDraftProvider(draftId).notifier);
    final count =
        draft.photos.length +
        draft.sentFiles.where((file) => file.isImage).length;
    return _UploadBox(
      label: switch (count) {
        0 => t('Upload IMG'),
        1 => t('1 image added'),
        _ => t('{count} images added', {'count': count}),
      },
      buttonLabel: t('Choose image'),
      onTap: () => pickSafely(context, notifier.addPhotos),
    );
  }
}

/// Adds a PDF to a draft.
class PdfUploadBox extends ConsumerWidget {
  final String draftId;

  const PdfUploadBox({super.key, required this.draftId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(homeworkDraftProvider(draftId));
    final notifier = ref.read(homeworkDraftProvider(draftId).notifier);
    return _UploadBox(
      label: draft.pdf?.name ?? _sentPdf(draft) ?? t('Upload PDF'),
      buttonLabel: t('Choose a file'),
      onTap: () => pickSafely(context, notifier.choosePdf),
    );
  }

  static String? _sentPdf(HomeworkDraft draft) {
    for (final file in draft.sentFiles) {
      if (!file.isImage) return file.name;
    }
    return null;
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
                colorFilter: AppColors.iconFilter,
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
                  color: AppColors.darkFill,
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
