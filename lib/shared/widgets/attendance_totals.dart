import 'package:flutter/material.dart';

import '../../core/l10n/app_language.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// How many students were there, or how many classes a student followed. Figma: three boxes next to each other.
class AttendanceTotals extends StatelessWidget {
  final int total;
  final int absent;

  const AttendanceTotals({
    super.key,
    required this.total,
    required this.absent,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        _Box(label: t('Total'), count: total, color: AppColors.absenceCardBg),
        _Box(
          label: t('Present'),
          count: total - absent,
          color: AppColors.selectedBg,
        ),
        _Box(label: t('Absent'), count: absent, color: AppColors.absentBg),
      ],
    );
  }
}

class _Box extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _Box({required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.heroCardBorder),
        ),
        // Read as "Present 4".
        child: MergeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyMuted,
              ),
              // Figma: "04".
              Text('$count'.padLeft(2, '0'), style: AppTypography.heading),
            ],
          ),
        ),
      ),
    );
  }
}
