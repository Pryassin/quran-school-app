import 'package:flutter/material.dart';

import '../../core/l10n/app_language.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_screen_header.dart';

/// Green top of the progress screen, with the average grade in a 72 px ring. Without
/// an average it encourages the student to start.
class ProgressHeader extends StatelessWidget {
  final String title;
  final VoidCallback onBack;

  /// From 0 to 100.
  final double? average;

  /// The name of the student, when somebody else looks.
  final String? studentName;

  const ProgressHeader({
    super.key,
    required this.title,
    required this.onBack,
    required this.average,
    this.studentName,
  });

  @override
  Widget build(BuildContext context) {
    final average = this.average;
    final name = studentName;
    final (headline, message) = switch (average) {
      null => (
        name == null
            ? t('Ready to start the journey')
            : t('{name} is ready to start the journey', {'name': name}),
        t('Every great scholar started with a single lesson'),
      ),
      // Not in Figma, which only shows a high average.
      < 50 => (
        name == null
            ? t('Keep Going')
            : t('Keep encouraging {name}', {'name': name}),
        t('Small steps lead to meaningful progress'),
      ),
      _ => (
        name == null
            ? t("You're Doing Great")
            : t('{name} is Doing Great', {'name': name}),
        t('Small steps lead to meaningful progress'),
      ),
    };

    return ColoredBox(
      color: AppColors.selectedBg,
      child: Column(
        children: [
          AppScreenHeader(title: title, onBack: onBack),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              spacing: 16,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        title,
                        style: AppTypography.cardMeta.copyWith(
                          color: AppColors.assignmentText,
                        ),
                      ),
                      Text(headline, style: AppTypography.heading),
                      Text(message, style: AppTypography.bodyMuted),
                    ],
                  ),
                ),
                if (average != null) _AverageRing(average: average),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AverageRing extends StatelessWidget {
  final double average;

  const _AverageRing({required this.average});

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 72,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: const EdgeInsets.all(3),
            child: ExcludeSemantics(
              child: CircularProgressIndicator(
                value: average / 100,
                strokeWidth: 6,
                strokeCap: StrokeCap.round,
                color: AppColors.gradeGreen,
                backgroundColor: AppColors.skeleton,
              ),
            ),
          ),
          Center(
            child: Text(
              '${average.round()}%',
              semanticsLabel: t('Average grade {grade}%', {
                'grade': average.round(),
              }),
              textScaler: TextScaler.noScaling,
              style: AppTypography.answerTitle,
            ),
          ),
        ],
      ),
    );
  }
}
