import 'package:flutter/material.dart';

import '../../core/l10n/app_language.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/app_chevron.dart';
import '../../core/widgets/app_screen_header.dart';
import '../../core/widgets/app_tappable.dart';

/// Month with arrows, above the days of that month. [day] is selected.
class ScheduleDayPicker extends StatelessWidget {
  final DateTime day;
  final ValueChanged<DateTime> onDayChanged;

  /// Called with -1 for the previous month and 1 for the next one.
  final ValueChanged<int> onMonthChanged;

  const ScheduleDayPicker({
    super.key,
    required this.day,
    required this.onDayChanged,
    required this.onMonthChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
          child: Row(
            children: [
              AppBackButton(
                tooltip: t('Previous month'),
                onPressed: () => onMonthChanged(-1),
              ),
              Expanded(
                child: Text(
                  formatScheduleMonth(day),
                  textAlign: TextAlign.center,
                  style: AppTypography.stateTitle,
                ),
              ),
              IconButton(
                tooltip: t('Next month'),
                onPressed: () => onMonthChanged(1),
                icon: AppChevron(color: AppColors.assignmentText),
              ),
            ],
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) => _DayStrip(
            // Scrolls to the selected day again in another month.
            key: ValueKey((day.year, day.month)),
            day: day,
            width: constraints.maxWidth,
            onChanged: onDayChanged,
          ),
        ),
      ],
    );
  }
}

/// Figma: chips of 76 x 48 with a radius of 12, 16 px apart.
class _DayStrip extends StatefulWidget {
  final DateTime day;
  final double width;
  final ValueChanged<DateTime> onChanged;

  const _DayStrip({
    super.key,
    required this.day,
    required this.width,
    required this.onChanged,
  });

  @override
  State<_DayStrip> createState() => _DayStripState();
}

class _DayStripState extends State<_DayStrip> {
  static const _gap = 16.0;

  ScrollController? _controller;

  int get _dayCount =>
      DateUtils.getDaysInMonth(widget.day.year, widget.day.month);

  double get _chipWidth => MediaQuery.textScalerOf(context).scale(76);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final extent = _chipWidth + _gap;
    final end = _dayCount * extent + _gap - widget.width;
    _controller ??= ScrollController(
      initialScrollOffset: ((widget.day.day - 1) * extent)
          .clamp(0, end < 0 ? 0 : end)
          .toDouble(),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.textScalerOf(context).scale(48),
      child: ListView.builder(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: _gap),
        itemExtent: _chipWidth + _gap,
        itemCount: _dayCount,
        itemBuilder: (context, index) {
          final date = DateTime(widget.day.year, widget.day.month, index + 1);
          return Padding(
            padding: const EdgeInsets.only(right: _gap),
            child: _DayChip(
              date: date,
              isSelected: date.day == widget.day.day,
              onTap: () => widget.onChanged(date),
            ),
          );
        },
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  final DateTime date;
  final bool isSelected;
  final VoidCallback onTap;

  const _DayChip({
    required this.date,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(12));
    return Semantics(
      selected: isSelected,
      child: AppTappable(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.selectedBg : null,
            borderRadius: radius,
            border: isSelected ? null : Border.all(color: AppColors.chipBorder),
          ),
          child: Text(
            formatDay(date),
            maxLines: 1,
            style: AppTypography.cardMeta.copyWith(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
