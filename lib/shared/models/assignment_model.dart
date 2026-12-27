import 'homework_submission.dart';

enum AssignmentStatus { pending, submitted, graded }

/// A file the teacher added to an assignment.
class AssignmentAttachment {
  final String name;
  final String url;

  const AssignmentAttachment({required this.name, required this.url});

  bool get isPdf => name.toLowerCase().endsWith('.pdf');
}

class StudentAssignment {
  final String id;
  final String title;
  final String description;
  final String subjectName;
  final String teacherName;
  final String? teacherPhotoId;

  /// The last day to send the homework.
  final DateTime dueDate;

  /// Files from the teacher. In the design, but not in the API yet.
  final List<AssignmentAttachment> attachments;

  /// What the student sent, or null if nothing was sent yet.
  final HomeworkSubmission? submission;

  /// From 0 to 100.
  final double? grade;
  final String? remarks;

  const StudentAssignment({
    required this.id,
    required this.title,
    required this.description,
    required this.subjectName,
    required this.teacherName,
    this.teacherPhotoId,
    required this.dueDate,
    this.attachments = const [],
    this.submission,
    this.grade,
    this.remarks,
  });

  factory StudentAssignment.fromJson(Map<String, dynamic> json) {
    final submission = json['submission'] as Map<String, dynamic>?;
    return StudentAssignment(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      subjectName: json['subjectName'] as String,
      teacherName: json['teacherName'] as String,
      teacherPhotoId: json['teacherPhotoId'] as String?,
      dueDate: DateTime.parse(json['dueDate'] as String),
      submission: submission == null
          ? null
          : HomeworkSubmission.fromJson(submission),
      grade: (submission?['grade'] as num?)?.toDouble(),
      remarks: submission?['remarks'] as String?,
    );
  }

  AssignmentStatus get status {
    if (grade != null) return AssignmentStatus.graded;
    return submission != null
        ? AssignmentStatus.submitted
        : AssignmentStatus.pending;
  }

  /// The backend compares days in UTC, so this does too.
  bool get isPastDue {
    final now = DateTime.now().toUtc();
    return DateTime.utc(
      dueDate.year,
      dueDate.month,
      dueDate.day,
    ).isBefore(DateTime.utc(now.year, now.month, now.day));
  }

  bool get canSubmit => status == AssignmentStatus.pending && !isPastDue;
}
