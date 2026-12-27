import 'homework_draft.dart';
import 'submitted_file.dart';

/// Homework that a teacher gave to a group.
class TeacherAssignment {
  final String id;
  final String groupId;
  final String className;
  final String subjectName;

  /// The title and the text.
  final WrittenAnswer instructions;
  final List<SubmittedFile> files;

  /// The last day to send the homework.
  final DateTime dueDate;

  const TeacherAssignment({
    required this.id,
    required this.groupId,
    required this.className,
    required this.subjectName,
    required this.instructions,
    this.files = const [],
    required this.dueDate,
  });

  factory TeacherAssignment.fromJson(Map<String, dynamic> json) =>
      TeacherAssignment(
        id: json['id'] as String,
        groupId: json['allocationId'] as String,
        className: json['className'] as String,
        subjectName: json['subjectName'] as String,
        instructions: WrittenAnswer.fromFormat(
          title: json['title'] as String,
          text: json['description'] as String? ?? '',
          formatJson: json['descriptionFormat'] as String?,
        ),
        files: SubmittedFile.listFromJson(json['files']),
        dueDate: DateTime.parse(json['dueDate'] as String),
      );

  String get title => instructions.title;

  /// To change what was sent.
  HomeworkDraft toDraft() => HomeworkDraft(
    answer: instructions,
    sentFiles: files,
    groupId: groupId,
    dueDate: dueDate,
  );
}
