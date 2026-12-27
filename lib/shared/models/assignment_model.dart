enum AssignmentStatus { pending, submitted, graded }

class StudentAssignment {
  final String id;
  final String allocationId;
  final String title;
  final String description;
  final String subjectName;
  final String className;
  final String teacherName;

  /// Asset path for now; becomes a URL once the API is connected.
  final String teacherPhoto;
  final DateTime dueDate;
  final String? fileUrl;
  final double? grade;
  final String? remarks;

  const StudentAssignment({
    required this.id,
    required this.allocationId,
    required this.title,
    required this.description,
    required this.subjectName,
    required this.className,
    required this.teacherName,
    required this.teacherPhoto,
    required this.dueDate,
    this.fileUrl,
    this.grade,
    this.remarks,
  });

  AssignmentStatus get status {
    if (grade != null) return AssignmentStatus.graded;
    if (fileUrl != null && fileUrl!.isNotEmpty) {
      return AssignmentStatus.submitted;
    }
    return AssignmentStatus.pending;
  }
}
