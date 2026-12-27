/// A lesson that takes place every week.
class Lesson {
  final String id;

  /// From [DateTime.monday] to [DateTime.sunday].
  final int weekday;

  /// "08:00", in the school's time.
  final String startTime;
  final String endTime;
  final String className;
  final String subjectName;
  final String teacherName;
  final String? teacherPhotoId;

  const Lesson({
    required this.id,
    required this.weekday,
    required this.startTime,
    required this.endTime,
    required this.className,
    required this.subjectName,
    required this.teacherName,
    this.teacherPhotoId,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    // The backend counts from Sunday, as 0.
    final day = json['day'] as int;
    return Lesson(
      id: json['id'] as String,
      weekday: day == 0 ? DateTime.sunday : day,
      startTime: _withoutSeconds(json['startTime'] as String),
      endTime: _withoutSeconds(json['endTime'] as String),
      className: json['className'] as String,
      subjectName: json['subjectName'] as String,
      teacherName: json['teacherName'] as String,
      teacherPhotoId: json['teacherPhotoId'] as String?,
    );
  }

  static String _withoutSeconds(String time) => time.substring(0, 5);
}
