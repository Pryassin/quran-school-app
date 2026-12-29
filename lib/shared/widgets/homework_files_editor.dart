import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/l10n/app_language.dart';
import '../../core/network/file_repository.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_file_icon.dart';
import '../../core/widgets/app_tappable.dart';
import '../../core/widgets/dashed_border.dart';
import '../models/homework_draft.dart';
import '../providers/homework_draft_provider.dart';
import 'pick_safely.dart';

/// The PDFs and photos of a draft, which can be removed. Photos are three per
/// row, followed by "Add". Figma: 16 px between columns and 24 px between rows.
class HomeworkFilesEditor extends ConsumerWidget {
  final String draftId;

  const HomeworkFilesEditor({super.key, required this.draftId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(homeworkDraftProvider(draftId));
    final notifier = ref.read(homeworkDraftProvider(draftId).notifier);
    final pdf = draft.pdf;

    return Column(
      spacing: 24,
      children: [
        for (final file in draft.sentFiles)
          if (!file.isImage)
            _PdfCard(
              name: file.name,
              sizeInBytes: file.sizeInBytes,
              onRemove: () => notifier.removeSentFile(file),
            ),
        if (pdf != null)
          _PdfCard(
            name: pdf.name,
            sizeInBytes: pdf.sizeInBytes,
            onRemove: notifier.removePdf,
          ),
        GridView.count(
          crossAxisCount: 3,
          crossAxisSpacing: 16,
          mainAxisSpacing: 24,
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final file in draft.sentFiles)
              if (file.isImage)
                _PhotoTile(
                  key: ValueKey(file.id),
                  image: ref.watch(fileImageProvider(file.id)),
                  onRemove: () => notifier.removeSentFile(file),
                ),
            for (final photo in draft.photos)
              _PhotoTile(
                key: ObjectKey(photo),
                image: FileImage(File(photo.path)),
                onRemove: () => notifier.removePhoto(photo),
              ),
            _AddPhotoTile(onTap: () => pickSafely(context, notifier.addPhotos)),
          ],
        ),
      ],
    );
  }
}

class _AddPhotoTile extends StatelessWidget {
  final VoidCallback onTap;

  const _AddPhotoTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppTappable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: DashedBorder(
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              children: [
                SvgPicture.asset(
                  'assets/icons/image.svg',
                  colorFilter: AppColors.iconFilter,
                  width: 24,
                  height: 24,
                ),
                const SizedBox(height: 4),
                Text(t('Add'), style: AppTypography.uploadLabel),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma: 64 high, radius 12, 40 px PDF icon.
class _PdfCard extends StatelessWidget {
  final String name;
  final int sizeInBytes;
  final VoidCallback onRemove;

  const _PdfCard({
    required this.name,
    required this.sizeInBytes,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.only(left: 12, top: 8, bottom: 8),
      child: Row(
        children: [
          const AppFileIcon('file_pdf', size: 40),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardBody.copyWith(
                    color: AppColors.navSelected,
                    height: 1.283,
                  ),
                ),
                Text(formatFileSize(sizeInBytes), style: AppTypography.caption),
              ],
            ),
          ),
          // 48 px touch area; the icon ends 12 px from the edge.
          IconButton(
            onPressed: onRemove,
            tooltip: t('Remove PDF'),
            icon: SvgPicture.asset(
              'assets/icons/trash.svg',
              colorFilter: AppColors.iconFilter,
              width: 24,
              height: 24,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  final ImageProvider? image;
  final VoidCallback onRemove;

  const _PhotoTile({super.key, required this.image, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final image = this.image;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Shows the edges of the tile behind transparent images.
          ColoredBox(color: AppColors.skeletonLight),
          if (image != null)
            Image(
              // Decodes a small copy, so many photos do not fill the memory.
              image: ResizeImage(image, width: 400),
              fit: BoxFit.cover,
              semanticLabel: t('Homework photo'),
              errorBuilder: (_, _, _) => ColoredBox(color: AppColors.skeleton),
            ),
          Positioned(
            top: 0,
            right: 0,
            // 48 px touch area with the icon 8 px from the corner.
            child: IconButton(
              onPressed: onRemove,
              tooltip: t('Remove photo'),
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
              constraints: const BoxConstraints.tightFor(width: 48, height: 48),
              // The icon is white, so it needs a dark disc on light photos.
              icon: DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.photoButtonBg,
                  shape: BoxShape.circle,
                ),
                child: SvgPicture.asset(
                  'assets/icons/close_circle.svg',
                  width: 24,
                  height: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
