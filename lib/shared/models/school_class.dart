/// A subject the student follows, with its teacher.
class Course {
  final String id;
  final String subjectName;
  final String description;
  final String teacherName;
  final String? teacherPhotoId;

  const Course({
    required this.id,
    required this.subjectName,
    required this.description,
    required this.teacherName,
    this.teacherPhotoId,
  });

  factory Course.fromJson(Map<String, dynamic> json) => Course(
    id: json['id'] as String,
    subjectName: json['subjectName'] as String,
    description: json['description'] as String? ?? '',
    teacherName: json['teacherName'] as String,
    teacherPhotoId: json['teacherPhotoId'] as String?,
  );
}

/// A class the student is in. The design calls it a group.
class SchoolClass {
  final String id;
  final String name;
  final List<Course> courses;

  const SchoolClass({
    required this.id,
    required this.name,
    required this.courses,
  });

  factory SchoolClass.fromJson(Map<String, dynamic> json) => SchoolClass(
    id: json['id'] as String,
    name: json['name'] as String,
    courses: [
      for (final course in json['courses'] as List<dynamic>)
        Course.fromJson(course as Map<String, dynamic>),
    ],
  );
}
