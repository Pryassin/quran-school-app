import 'homework_draft.dart';
import 'homework_submission.dart';
import 'submitted_file.dart';

enum AssignmentStatus { pending, submitted, graded }

class StudentAssignment {
  final String id;
  final String title;

  /// Has no title of its own.
  final WrittenAnswer instructions;

  /// From the teacher.
  final List<SubmittedFile> files;
  final String subjectName;
  final String teacherName;
  final String? teacherPhotoId;

  /// The last day to send the homework.
  final DateTime dueDate;

  /// What the student sent, or null if nothing was sent yet.
  final HomeworkSubmission? submission;

  /// From 0 to 100.
  final double? grade;
  final String? remarks;

  const StudentAssignment({
    required this.id,
    required this.title,
    required this.instructions,
    this.files = const [],
    required this.subjectName,
    required this.teacherName,
    this.teacherPhotoId,
    required this.dueDate,
    this.submission,
    this.grade,
    this.remarks,
  });

  factory StudentAssignment.fromJson(Map<String, dynamic> json) {
    final submission = json['submission'] as Map<String, dynamic>?;
    return StudentAssignment(
      id: json['id'] as String,
      title: json['title'] as String,
      instructions: WrittenAnswer.fromFormat(
        title: '',
        text: json['description'] as String? ?? '',
        formatJson: json['descriptionFormat'] as String?,
      ),
      files: SubmittedFile.listFromJson(json['files']),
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
