import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../theme/app_colors.dart';
import 'app_sheet.dart';
import 'app_text_link.dart';
import 'app_wide_button.dart';

/// Asks for a day, from the Figma frame "Attendence Date". Null when nothing
/// was chosen.
Future<DateTime?> showCalendarSheet(
  BuildContext context, {
  required DateTime selected,
  required DateTime firstDay,
  required DateTime lastDay,
}) => showAppSheet<DateTime>(
  context,
  _CalendarSheet(selected: selected, firstDay: firstDay, lastDay: lastDay),
);

class _CalendarSheet extends StatefulWidget {
  final DateTime selected;
  final DateTime firstDay;
  final DateTime lastDay;

  const _CalendarSheet({
    required this.selected,
    required this.firstDay,
    required this.lastDay,
  });

  @override
  State<_CalendarSheet> createState() => _CalendarSheetState();
}

class _CalendarSheetState extends State<_CalendarSheet> {
  late DateTime _day = widget.selected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DatePickerTheme(
            data: DatePickerThemeData(
              dayBackgroundColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? AppColors.greenFill
                    : null,
              ),
              todayForegroundColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? Colors.white
                    : AppColors.primaryGreen,
              ),
              todayBackgroundColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? AppColors.greenFill
                    : null,
              ),
              todayBorder: BorderSide(color: AppColors.primaryGreen),
            ),
            child: CalendarDatePicker(
              initialDate: _day,
              firstDate: widget.firstDay,
              lastDate: widget.lastDay,
              onDateChanged: (day) => _day = day,
            ),
          ),
          AppWideButton(
            label: t('Confirm'),
            onPressed: () => Navigator.pop(context, _day),
          ),
          AppTextLink(label: t('Cancel'), onTap: () => Navigator.pop(context)),
        ],
      ),
    );
  }
}
