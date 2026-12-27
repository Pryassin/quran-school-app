/// A group of the teacher, as the backend sends it. Its id is "Class A Tajweed".
Map<String, Object?> teacherGroup(
  String className,
  String subject, {
  int homeworkToGrade = 0,
  List<String> students = const ['Amine Sample', 'Sara Sample'],
}) => {
  'id': '$className $subject',
  'className': className,
  'subjectName': subject,
  'homeworkToGrade': homeworkToGrade,
  'students': [
    for (final name in students) {'id': name, 'fullName': name},
  ],
};
