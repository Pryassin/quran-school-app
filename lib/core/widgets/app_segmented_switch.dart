import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'app_check_icon.dart';
import 'app_tappable.dart';

/// Switch between two lists. Figma: a 32 px pill inside a 56 px row; the
/// whole row height can be tapped.
class AppSegmentedSwitch extends StatelessWidget {
  final String firstLabel;
  final String secondLabel;
  final bool isSecond;
  final ValueChanged<bool> onChanged;

  const AppSegmentedSwitch({
    super.key,
    required this.firstLabel,
    required this.secondLabel,
    required this.isSecond,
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
              label: firstLabel,
              isSelected: !isSecond,
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(100),
              ),
              onTap: () => onChanged(false),
            ),
          ),
          Expanded(
            child: _Segment(
              label: secondLabel,
              isSelected: isSecond,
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
                  const AppCheckIcon(color: AppColors.selectedText),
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
