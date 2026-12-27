const _months = [
  ...['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
  ...['Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
];

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// "05-12-2025", the day first.
String formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day-$month-${date.year}';
}

/// "2025-12-05", as the backend reads it.
String formatApiDate(DateTime date) => DateTime.utc(
  date.year,
  date.month,
  date.day,
).toIso8601String().substring(0, 10);

/// "Dec 05, 2025", as in the teacher app.
String formatLongDate(DateTime date) =>
    '${_months[date.month - 1]} ${date.day.toString().padLeft(2, '0')}, '
    '${date.year}';

/// "Dec 2025".
String formatMonth(DateTime date) => '${_months[date.month - 1]} ${date.year}';

/// "Dec - 2025", as on the schedule.
String formatScheduleMonth(DateTime date) =>
    '${_months[date.month - 1]} - ${date.year}';

/// "Sun, 5".
String formatDay(DateTime date) =>
    '${_weekdays[date.weekday - 1]}, ${date.day}';
