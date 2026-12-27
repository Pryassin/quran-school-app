import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_screen_header.dart';
import '../../../core/widgets/app_tappable.dart';
import '../../../core/widgets/app_wide_button.dart';
import '../../../core/widgets/dashed_border.dart';
import '../../../shared/models/homework_draft.dart';
import '../providers/homework_draft_provider.dart';
import 'widgets/homework_form.dart';
import 'widgets/pending_assignment_view.dart';

/// Last check before sending, from the Figma frame "HW Submission preview".
class HomeworkPreviewScreen extends ConsumerStatefulWidget {
  final String assignmentId;

  const HomeworkPreviewScreen({super.key, required this.assignmentId});

  @override
  ConsumerState<HomeworkPreviewScreen> createState() =>
      _HomeworkPreviewScreenState();
}

class _HomeworkPreviewScreenState extends ConsumerState<HomeworkPreviewScreen> {
  bool _isSubmitting = false;

  Future<void> _submit() async {
    final provider = homeworkDraftProvider(widget.assignmentId);
    if (ref.read(provider).isEmpty) {
      showHomeworkMessage(context, emptyHomeworkMessage);
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      await ref.read(provider.notifier).submit();
      if (mounted) context.go('/student/homework-submitted');
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      showHomeworkMessage(context, homeworkErrorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = homeworkDraftProvider(widget.assignmentId);
    final draft = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final pdf = draft.pdf;

    return PopScope(
      canPop: !_isSubmitting,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          // Nothing can be changed while the homework is being sent.
          child: AbsorbPointer(
            absorbing: _isSubmitting,
            child: PendingAssignmentView(
              assignmentId: widget.assignmentId,
              header: AppScreenHeader(
                title: 'Preview',
                onBack: () => context.pop(),
              ),
              child: HomeworkForm(
                assignmentId: widget.assignmentId,
                answer: draft.answer,
                button: AppWideButton(
                  label: 'Submit',
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
                children: [
                  const SizedBox(height: 32),
                  if (pdf != null) ...[
                    _PdfCard(pdf: pdf, onRemove: notifier.removePdf),
                    const SizedBox(height: 24),
                  ],
                  _PhotoGrid(
                    photos: draft.photos,
                    onRemove: notifier.removePhoto,
                    onAdd: () => pickSafely(context, notifier.addPhotos),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma: 64 high, radius 12, 40 px PDF icon.
class _PdfCard extends StatelessWidget {
  final HomeworkPdf pdf;
  final VoidCallback onRemove;

  const _PdfCard({required this.pdf, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.only(left: 12, top: 4, bottom: 4),
      decoration: BoxDecoration(
        color: AppColors.assignmentCardBg,
        borderRadius: BorderRadius.circular(12),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.heroCardBorder),
      ),
      child: Row(
        children: [
          SvgPicture.asset('assets/icons/file_pdf.svg', width: 40, height: 40),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  pdf.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardBody.copyWith(
                    color: AppColors.navSelected,
                    height: 1.283,
                  ),
                ),
                Text(
                  _formatSize(pdf.sizeInBytes),
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          // 48 px touch area; the icon ends 12 px from the edge.
          IconButton(
            onPressed: onRemove,
            tooltip: 'Remove PDF',
            icon: SvgPicture.asset(
              'assets/icons/trash.svg',
              width: 24,
              height: 24,
            ),
          ),
        ],
      ),
    );
  }

  static String _formatSize(int bytes) {
    const megabyte = 1024 * 1024;
    if (bytes < megabyte) return '${(bytes / 1024).ceil()} KB';
    final size = (bytes / megabyte).toStringAsFixed(1);
    return '${size.replaceFirst('.0', '')} MB';
  }
}

/// Three photos per row, followed by "Add". Figma: 16 px between columns and
/// 24 px between rows.
class _PhotoGrid extends StatelessWidget {
  final List<XFile> photos;
  final ValueChanged<XFile> onRemove;
  final VoidCallback onAdd;

  const _PhotoGrid({
    required this.photos,
    required this.onRemove,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      crossAxisSpacing: 16,
      mainAxisSpacing: 24,
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final photo in photos)
          _PhotoTile(
            key: ObjectKey(photo),
            photo: photo,
            onRemove: () => onRemove(photo),
          ),
        AppTappable(
          onTap: onAdd,
          borderRadius: BorderRadius.circular(12),
          child: DashedBorder(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  children: [
                    SvgPicture.asset(
                      'assets/icons/image.svg',
                      width: 24,
                      height: 24,
                    ),
                    const SizedBox(height: 4),
                    const Text('Add', style: AppTypography.uploadLabel),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PhotoTile extends StatelessWidget {
  final XFile photo;
  final VoidCallback onRemove;

  const _PhotoTile({super.key, required this.photo, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Shows the edges of the tile behind transparent images.
          const ColoredBox(color: AppColors.skeletonLight),
          Image.file(
            File(photo.path),
            fit: BoxFit.cover,
            // Decodes a small copy, so many photos do not fill the memory.
            cacheWidth: 400,
            semanticLabel: 'Homework photo',
            errorBuilder: (_, _, _) =>
                const ColoredBox(color: AppColors.skeleton),
          ),
          Positioned(
            top: 0,
            right: 0,
            // 48 px touch area with the icon 8 px from the corner.
            child: IconButton(
              onPressed: onRemove,
              tooltip: 'Remove photo',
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
