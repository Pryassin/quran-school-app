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
  final String allocationId;
  final String title;
  final String description;
  final String subjectName;
  final String className;
  final String teacherName;

  /// Asset path for now; becomes a URL once the API is connected.
  final String teacherPhoto;
  final DateTime dueDate;

  /// Files from the teacher. In the design, but not in the API yet.
  final List<AssignmentAttachment> attachments;

  /// The student's own submission.
  final String? fileUrl;

  /// From 0 to 100.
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
    this.attachments = const [],
    this.fileUrl,
    this.grade,
    this.remarks,
  });

  StudentAssignment copyWith({String? fileUrl}) => StudentAssignment(
    id: id,
    allocationId: allocationId,
    title: title,
    description: description,
    subjectName: subjectName,
    className: className,
    teacherName: teacherName,
    teacherPhoto: teacherPhoto,
    dueDate: dueDate,
    attachments: attachments,
    fileUrl: fileUrl ?? this.fileUrl,
    grade: grade,
    remarks: remarks,
  );

  AssignmentStatus get status {
    if (grade != null) return AssignmentStatus.graded;
    if (fileUrl != null && fileUrl!.isNotEmpty) {
      return AssignmentStatus.submitted;
    }
    return AssignmentStatus.pending;
  }
}
