/// A student in a group of the teacher.
class GroupStudent {
  final String id;
  final String fullName;
  final String? photoId;

  const GroupStudent({required this.id, required this.fullName, this.photoId});

  factory GroupStudent.fromJson(Map<String, dynamic> json) => GroupStudent(
    id: json['id'] as String,
    fullName: json['fullName'] as String,
    photoId: json['photoId'] as String?,
  );
}

/// A class with the subject the teacher gives it. A class with two subjects
/// of the same teacher is two groups.
class TeacherGroup {
  final String id;
  final String className;
  final String subjectName;

  /// How many homeworks have no grade yet.
  final int homeworkToGrade;
  final List<GroupStudent> students;

  const TeacherGroup({
    required this.id,
    required this.className,
    required this.subjectName,
    required this.homeworkToGrade,
    required this.students,
  });

  /// "Class A - Tajweed".
  String get name => '$className - $subjectName';

  factory TeacherGroup.fromJson(Map<String, dynamic> json) => TeacherGroup(
    id: json['id'] as String,
    className: json['className'] as String,
    subjectName: json['subjectName'] as String,
    homeworkToGrade: json['homeworkToGrade'] as int,
    students: [
      for (final student in json['students'] as List<dynamic>)
        GroupStudent.fromJson(student as Map<String, dynamic>),
    ],
  );
}
