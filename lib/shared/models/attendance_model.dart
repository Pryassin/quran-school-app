/// In the order of the backend, which sends the position as a number.
enum AttendanceStatus { present, absent }

/// Whether the student was at one class.
class AttendanceRecord {
  final String id;
  final DateTime date;
  final String subjectName;
  final String teacherName;
  final String? teacherPhotoId;
  final AttendanceStatus status;

  const AttendanceRecord({
    required this.id,
    required this.date,
    required this.subjectName,
    required this.teacherName,
    this.teacherPhotoId,
    required this.status,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) =>
      AttendanceRecord(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        subjectName: json['subjectName'] as String,
        teacherName: json['teacherName'] as String,
        teacherPhotoId: json['teacherPhotoId'] as String?,
        status: AttendanceStatus.values[json['status'] as int],
      );

  bool get isAbsent => status == AttendanceStatus.absent;
}
