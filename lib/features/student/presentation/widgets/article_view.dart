import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/skeleton_bone.dart';

const _imageHeight = 160.0;

/// An image, a title and a text, as on the course and news pages.
class ArticleView extends StatelessWidget {
  /// Null while it loads. See [hasImage].
  final ImageProvider? image;

  /// Whether to leave room for [image].
  final bool hasImage;
  final String title;
  final String text;

  /// Between the title and the text.
  final Widget? details;

  const ArticleView({
    super.key,
    this.image,
    this.hasImage = true,
    required this.title,
    required this.text,
    this.details,
  });

  @override
  Widget build(BuildContext context) {
    final image = this.image;
    final details = this.details;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        if (hasImage)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _ArticleImage(image: image),
          ),
        Text(title, style: AppTypography.heading),
        if (details != null)
          Padding(padding: const EdgeInsets.only(top: 16), child: details),
        const SizedBox(height: 16),
        Text(text, style: AppTypography.article),
      ],
    );
  }
}

/// Keeps the proportions of [image], unless it would fill the screen.
class _ArticleImage extends StatelessWidget {
  final ImageProvider? image;

  const _ArticleImage({required this.image});

  @override
  Widget build(BuildContext context) {
    final image = this.image;
    const placeholder = SizedBox(height: _imageHeight, width: double.infinity);
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ColoredBox(
        color: AppColors.skeletonLight,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 360),
          child: image == null
              ? placeholder
              : Image(
                  image: image,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => placeholder,
                ),
        ),
      ),
    );
  }
}

/// Loading state of an [ArticleView] page.
class ArticleSkeleton extends StatelessWidget {
  final String label;

  const ArticleSkeleton({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return SkeletonPage(
      label: label,
      children: [
        const SkeletonHeader(),
        const SizedBox(height: 24),
        const SkeletonBone(width: double.infinity, height: _imageHeight),
        const SizedBox(height: 16),
        const Align(
          alignment: Alignment.centerLeft,
          child: SkeletonBone(width: 200, height: 24),
        ),
        const SizedBox(height: 24),
        for (var line = 0; line < 8; line++)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: SkeletonBone(width: double.infinity, height: 12),
          ),
      ],
    );
  }
}
