import '../l10n/app_language.dart';

const _months = [
  ...['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
  ...['Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
];

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String _month(DateTime date) => t(_months[date.month - 1]);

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

/// "Dec 05, 2025", as in the teacher app. In French "05 Déc 2025".
String formatLongDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  return switch (AppLanguage.current) {
    AppLanguage.english => '${_month(date)} $day, ${date.year}',
    AppLanguage.french => '$day ${_month(date)} ${date.year}',
  };
}

/// "Dec 2025".
String formatMonth(DateTime date) => '${_month(date)} ${date.year}';

/// "Dec - 2025", as on the schedule.
String formatScheduleMonth(DateTime date) => '${_month(date)} - ${date.year}';

/// "Sun, 5".
String formatDay(DateTime date) =>
    '${t(_weekdays[date.weekday - 1])}, ${date.day}';
