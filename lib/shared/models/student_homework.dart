import 'homework_submission.dart';

/// Homework that a student sent, as the teacher sees it.
class StudentHomework {
  final String id;
  final String assignmentId;
  final String assignmentTitle;
  final String studentName;
  final String? studentPhotoId;
  final HomeworkSubmission submission;

  /// In the time of the phone.
  final DateTime sentAt;

  /// From 0 to 100, or null when it is not graded yet.
  final double? grade;
  final String remarks;

  const StudentHomework({
    required this.id,
    required this.assignmentId,
    required this.assignmentTitle,
    required this.studentName,
    this.studentPhotoId,
    required this.submission,
    required this.sentAt,
    this.grade,
    this.remarks = '',
  });

  factory StudentHomework.fromJson(Map<String, dynamic> json) =>
      StudentHomework(
        id: json['id'] as String,
        assignmentId: json['assignmentId'] as String,
        assignmentTitle: json['assignmentTitle'] as String,
        studentName: json['studentName'] as String,
        studentPhotoId: json['studentPhotoId'] as String?,
        submission: HomeworkSubmission.fromJson(json),
        sentAt: DateTime.parse(json['submittedAt'] as String).toLocal(),
        grade: (json['grade'] as num?)?.toDouble(),
        remarks: json['remarks'] as String? ?? '',
      );

  bool get isCorrected => grade != null;
}
