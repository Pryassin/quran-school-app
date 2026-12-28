import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/l10n/app_language.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';

/// The text that parents agree to. Changing what it says needs a new
/// `agreementTextVersion`.
class AgreementTextCard extends StatelessWidget {
  const AgreementTextCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        spacing: 16,
        children: [
          _Point(
            icon: 'format_list',
            title: t('What we keep'),
            text: t(
              'Your child’s name, username and class, attendance, homework, '
              'grades and teachers’ remarks. A photo and contact details only '
              'if they are added.',
            ),
          ),
          _Point(
            icon: 'edit',
            title: t('Why'),
            text: t(
              'To teach your child, follow their progress and keep you '
              'informed.',
            ),
          ),
          _Point(
            icon: 'eye',
            title: t('Who can see it'),
            text: t('You, your child, their teachers and the school’s admins.'),
          ),
          _Point(
            icon: 'trash',
            title: t('For how long'),
            text: t(
              'It is deleted 30 days after your child leaves the school.',
            ),
          ),
        ],
      ),
    );
  }
}

class _Point extends StatelessWidget {
  final String icon;
  final String title;
  final String text;

  const _Point({required this.icon, required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          SvgPicture.asset(
            'assets/icons/$icon.svg',
            width: 24,
            height: 24,
            colorFilter: AppColors.greenIconFilter,
            excludeFromSemantics: true,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  title,
                  style: AppTypography.answerTitle.copyWith(height: 1.25),
                ),
                Text(text, style: AppTypography.listBody),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
