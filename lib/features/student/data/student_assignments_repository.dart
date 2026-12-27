import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../../../core/network/api_error.dart';
import '../../../core/network/file_repository.dart';
import '../../../shared/models/assignment_model.dart';
import '../../../shared/models/homework_draft.dart';

enum HomeworkFailure {
  noConnection,
  alreadySent,
  pastDue,
  fileTooLarge,
  wrongFileType,
  tooManyFiles,
  unknown,
}

class HomeworkException implements Exception {
  final HomeworkFailure failure;

  const HomeworkException(this.failure);

  @override
  String toString() => 'HomeworkException: ${failure.name}';
}

/// Loads assignments and sends homework.
class StudentAssignmentsRepository {
  /// Limit of the backend.
  static const maxFiles = 20;

  final Dio _client;
  final FileRepository _files;

  const StudentAssignmentsRepository(this._client, this._files);

  Future<List<StudentAssignment>> getAssignments() async {
    final response = await _client.get<List<dynamic>>('assignments/my');
    return [
      for (final item in response.data!)
        StudentAssignment.fromJson(item as Map<String, dynamic>),
    ];
  }

  /// Sends the files, then the homework. Files in [uploadedIds] are not sent
  /// again, and new ones are added to it. Throws a [HomeworkException] if
  /// something could not be sent.
  Future<void> submitHomework(
    String assignmentId,
    HomeworkDraft draft,
    Map<XFile, String> uploadedIds,
  ) async {
    final answer = draft.answer;
    final title = answer.title.trim();
    final hasText = answer.text.trim().isNotEmpty;
    try {
      final fileIds = [
        for (final file in [?draft.pdf?.file, ...draft.photos])
          uploadedIds[file] ??= await _files.upload(
            file,
            // The picker can give the PDF a temporary name.
            name: identical(file, draft.pdf?.file) ? draft.pdf!.name : null,
          ),
      ];
      await _client.post<dynamic>(
        'submissions',
        data: {
          'assignmentId': assignmentId,
          if (title.isNotEmpty) 'answerTitle': title,
          if (hasText) 'answerText': answer.text,
          if (hasText) 'answerFormat': answer.formatJson,
          'fileIds': fileIds,
        },
      );
    } on DioException catch (error) {
      // The files are gone from the backend, so they have to be sent again.
      if (error.code == 'Submission.InvalidFiles') uploadedIds.clear();
      throw HomeworkException(_failureOf(error));
    }
  }

  static HomeworkFailure _failureOf(DioException error) {
    if (error.isConnectionProblem) return HomeworkFailure.noConnection;
    return switch (error.code) {
      'Submission.AlreadySubmitted' => HomeworkFailure.alreadySent,
      'Assignment.PastDueDate' => HomeworkFailure.pastDue,
      'File.TooLarge' => HomeworkFailure.fileTooLarge,
      'File.InvalidType' => HomeworkFailure.wrongFileType,
      _ => HomeworkFailure.unknown,
    };
  }
}
