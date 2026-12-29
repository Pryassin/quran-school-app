import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../../../core/network/api_client.dart';
import '../../../core/network/file_repository.dart';
import '../../../shared/data/homework_files.dart';
import '../../../shared/models/assignment_model.dart';
import '../../../shared/models/homework_draft.dart';

/// Loads assignments and sends homework.
class StudentAssignmentsRepository {
  final Dio _client;
  final FileRepository _files;

  const StudentAssignmentsRepository(this._client, this._files);

  Future<List<StudentAssignment>> getAssignments() =>
      _client.getList('assignments/my', StudentAssignment.fromJson);

  /// See [HomeworkFiles.sendHomework].
  Future<void> submitHomework(
    String assignmentId,
    HomeworkDraft draft,
    Map<XFile, String> uploadedIds,
  ) {
    final answer = draft.answer;
    final title = answer.title.trim();
    final hasText = answer.text.trim().isNotEmpty;
    return _files.sendHomework(
      draft,
      uploadedIds,
      (fileIds) => _client.post<dynamic>(
        'submissions',
        data: {
          'assignmentId': assignmentId,
          if (title.isNotEmpty) 'answerTitle': title,
          if (hasText) 'answerText': answer.text,
          if (hasText) 'answerFormat': answer.formatJson,
          'fileIds': fileIds,
        },
      ),
    );
  }
}
