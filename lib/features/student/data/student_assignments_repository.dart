import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../../../core/network/api_error.dart';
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
  /// Limits of the backend.
  static const maxFileSize = 10 * 1024 * 1024;
  static const maxFiles = 20;

  final Dio _client;

  const StudentAssignmentsRepository(this._client);

  Future<List<StudentAssignment>> getAssignments() async {
    final response = await _client.get<List<dynamic>>('assignments/my');
    return [
      for (final item in response.data!)
        StudentAssignment.fromJson(item as Map<String, dynamic>),
    ];
  }

  /// Downloads a file that was sent with a homework.
  Future<Uint8List> getFile(String id) async {
    final response = await _client.get<List<int>>(
      'files/$id',
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data!);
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
          uploadedIds[file] ??= await _upload(
            file,
            // The picker can give the PDF a temporary name.
            identical(file, draft.pdf?.file) ? draft.pdf!.name : file.name,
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

  Future<String> _upload(XFile file, String name) async {
    final response = await _client.post<Map<String, dynamic>>(
      'files/upload',
      data: FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path, filename: name),
      }),
    );
    return response.data!['id'] as String;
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
