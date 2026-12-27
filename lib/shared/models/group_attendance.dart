import 'attendance_model.dart';

/// Whether one student was there.
class StudentAttendance {
  final String studentId;
  final String studentName;
  final String? studentPhotoId;
  final AttendanceStatus status;

  const StudentAttendance({
    required this.studentId,
    required this.studentName,
    this.studentPhotoId,
    required this.status,
  });

  factory StudentAttendance.fromJson(Map<String, dynamic> json) =>
      StudentAttendance(
        studentId: json['studentId'] as String,
        studentName: json['studentName'] as String,
        studentPhotoId: json['studentPhotoId'] as String?,
        status: AttendanceStatus.values[json['status'] as int],
      );

  bool get isAbsent => status == AttendanceStatus.absent;
}

/// The attendance of a group on one day.
class GroupAttendance {
  final DateTime date;
  final List<StudentAttendance> records;

  const GroupAttendance({required this.date, required this.records});

  factory GroupAttendance.fromJson(Map<String, dynamic> json) =>
      GroupAttendance(
        date: DateTime.parse(json['date'] as String),
        records: [
          for (final record in json['records'] as List<dynamic>)
            StudentAttendance.fromJson(record as Map<String, dynamic>),
        ],
      );

  Set<String> get absentIds => {
    for (final record in records)
      if (record.isAbsent) record.studentId,
  };
}
