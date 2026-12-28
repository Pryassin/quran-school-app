import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_language.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_card.dart';
import '../providers/homework_draft_provider.dart';

/// The text of a draft. Opens the text editor. Figma: radius 12, padding 16,
/// with a 24 px edit icon.
class WrittenTextCard extends ConsumerWidget {
  final String draftId;

  /// Shown while there is no text.
  final String? hint;

  /// The path of the text editor.
  final String editorPath;

  const WrittenTextCard({
    super.key,
    required this.draftId,
    this.hint,
    required this.editorPath,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answer = ref.watch(homeworkDraftProvider(draftId)).answer;
    final title = answer.title.trim();
    final text = answer.text.trim().replaceAll(RegExp(r'\s+'), ' ');

    return AppCard(
      onTap: () => context.push(editorPath),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  title.isEmpty ? t('Title') : title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.answerTitle,
                ),
                Text(
                  text.isEmpty ? hint ?? t('Answer') : text,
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
            colorFilter: AppColors.greenIconFilter,
            width: 24,
            height: 24,
            semanticsLabel: t('Edit'),
          ),
        ],
      ),
    );
  }
}
