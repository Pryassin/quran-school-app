import 'homework_draft.dart';

/// A file that was sent with a homework.
class SubmittedFile {
  final String id;
  final String name;
  final String contentType;
  final int sizeInBytes;

  const SubmittedFile({
    required this.id,
    required this.name,
    required this.contentType,
    required this.sizeInBytes,
  });

  factory SubmittedFile.fromJson(Map<String, dynamic> json) => SubmittedFile(
    id: json['id'] as String,
    name: json['fileName'] as String,
    contentType: json['contentType'] as String,
    sizeInBytes: json['sizeInBytes'] as int,
  );

  bool get isImage => contentType.startsWith('image/');
}

/// Homework that was sent, as the backend saved it.
class HomeworkSubmission {
  final WrittenAnswer answer;
  final List<SubmittedFile> files;

  const HomeworkSubmission({
    this.answer = const WrittenAnswer(),
    this.files = const [],
  });

  factory HomeworkSubmission.fromJson(Map<String, dynamic> json) =>
      HomeworkSubmission(
        answer: WrittenAnswer.fromFormat(
          title: json['answerTitle'] as String? ?? '',
          text: json['answerText'] as String? ?? '',
          formatJson: json['answerFormat'] as String?,
        ),
        files: [
          for (final file in json['files'] as List<dynamic>? ?? const [])
            SubmittedFile.fromJson(file as Map<String, dynamic>),
        ],
      );

  bool get isEmpty => answer.isEmpty && files.isEmpty;
}
