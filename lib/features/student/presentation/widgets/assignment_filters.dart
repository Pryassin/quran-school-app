import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_tappable.dart';

/// Pending / Submitted switch. Figma: a 32 px pill inside a 56 px row; the
/// whole row height can be tapped.
class AssignmentStatusSwitch extends StatelessWidget {
  final bool showSubmitted;
  final ValueChanged<bool> onChanged;

  const AssignmentStatusSwitch({
    super.key,
    required this.showSubmitted,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _Segment(
              label: 'Pending',
              isSelected: !showSubmitted,
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(100),
              ),
              onTap: () => onChanged(false),
            ),
          ),
          Expanded(
            child: _Segment(
              label: 'Submitted',
              isSelected: showSubmitted,
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(100),
              ),
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  final String label;
  final bool isSelected;
  final BorderRadius borderRadius;
  final VoidCallback onTap;

  const _Segment({
    required this.label,
    required this.isSelected,
    required this.borderRadius,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: isSelected,
      child: AppTappable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 20),
          child: Container(
            constraints: const BoxConstraints(minHeight: 32),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.selectedBg : null,
              borderRadius: borderRadius,
              border: Border.all(color: AppColors.selectedBg),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isSelected) ...[
                  const _CheckIcon(color: AppColors.selectedText),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.controlLabel.copyWith(
                      color: isSelected
                          ? AppColors.selectedText
                          : AppColors.unselectedSegmentText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Subject chips. Tapping the selected chip again shows every subject.
/// Figma: 32 px chips inside a 64 px row; the whole row height can be tapped.
class SubjectFilter extends StatelessWidget {
  final List<String> subjects;
  final String? selected;
  final ValueChanged<String?> onChanged;

  const SubjectFilter({
    super.key,
    required this.subjects,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        spacing: 8,
        children: [
          for (final subject in subjects)
            _SubjectChip(
              label: subject,
              isSelected: subject == selected,
              onTap: () => onChanged(subject == selected ? null : subject),
            ),
        ],
      ),
    );
  }
}

class _SubjectChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SubjectChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: isSelected,
      child: AppTappable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Container(
            constraints: const BoxConstraints(minHeight: 32),
            padding: EdgeInsets.only(left: isSelected ? 8 : 16, right: 16),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.selectedBg : null,
              borderRadius: BorderRadius.circular(142),
            ),
            // In front, so the border does not add to the padding.
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(142),
              border: isSelected
                  ? null
                  : Border.all(color: AppColors.chipBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isSelected) ...[
                  const _CheckIcon(color: AppColors.selectedChipIcon),
                  const SizedBox(width: 8),
                ],
                Text(
                  label,
                  style: AppTypography.controlLabel.copyWith(
                    color: isSelected
                        ? AppColors.selectedText
                        : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckIcon extends StatelessWidget {
  final Color color;

  const _CheckIcon({required this.color});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/icons/check.png',
      width: 18,
      height: 18,
      color: color,
    );
  }
}
