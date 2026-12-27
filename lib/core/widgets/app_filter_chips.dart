import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'app_check_icon.dart';
import 'app_tappable.dart';

/// Row of filters. Tapping the selected one again removes the filter. The row
/// scrolls to the filter that is selected at first.
/// Figma: 32 px chips inside a 64 px row; the whole row height can be tapped.
class AppFilterChips extends StatefulWidget {
  final List<String> options;
  final String? selected;
  final ValueChanged<String?> onChanged;

  const AppFilterChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  State<AppFilterChips> createState() => _AppFilterChipsState();
}

class _AppFilterChipsState extends State<AppFilterChips> {
  final _selectedKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chip = _selectedKey.currentContext;
      if (chip != null) Scrollable.ensureVisible(chip, alignment: 0.5);
    });
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        spacing: 8,
        children: [
          for (final option in widget.options)
            _Chip(
              key: option == selected ? _selectedKey : null,
              label: option,
              isSelected: option == selected,
              onTap: () => widget.onChanged(option == selected ? null : option),
            ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _Chip({
    super.key,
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
                  const AppCheckIcon(color: AppColors.selectedChipIcon),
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
