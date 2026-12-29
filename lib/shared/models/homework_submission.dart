import 'homework_draft.dart';
import 'submitted_file.dart';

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
        files: SubmittedFile.listFromJson(json['files']),
      );

  bool get isEmpty => answer.isEmpty && files.isEmpty;
}
