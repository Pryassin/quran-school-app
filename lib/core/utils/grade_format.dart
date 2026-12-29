/// 18.0 becomes "18", 17.5 stays "17.5".
String formatGrade(double grade) =>
    grade == grade.roundToDouble() ? grade.toStringAsFixed(0) : '$grade';

/// Reads "85" or "85,5". Null when it is not a grade from 0 to 100.
double? parseGrade(String text) {
  final grade = double.tryParse(text.trim().replaceFirst(',', '.'));
  return grade == null || grade < 0 || grade > 100 ? null : grade;
}
