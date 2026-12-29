import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../../../core/network/api_client.dart';
import '../../../core/network/file_repository.dart';
import '../../../core/utils/date_format.dart';
import '../../../shared/data/homework_files.dart';
import '../../../shared/models/homework_draft.dart';
import '../../../shared/models/teacher_assignment.dart';

/// Homework that the teacher gives.
class TeacherAssignmentsRepository {
  final Dio _client;
  final FileRepository _files;

  const TeacherAssignmentsRepository(this._client, this._files);

  /// The newest first.
  Future<List<TeacherAssignment>> getAssignments() =>
      _client.getList('assignments/teaching', TeacherAssignment.fromJson);

  /// Creates an assignment, or changes the one with this [id]. The group of an
  /// assignment stays the same. See [HomeworkFiles.sendHomework].
  Future<void> save(
    String? id,
    HomeworkDraft draft,
    Map<XFile, String> uploadedIds,
  ) {
    final instructions = draft.answer;
    final hasText = instructions.text.trim().isNotEmpty;
    return _files.sendHomework(draft, uploadedIds, (fileIds) {
      final data = {
        if (id == null) 'allocationId': draft.groupId,
        'title': instructions.title.trim(),
        if (hasText) 'description': instructions.text,
        if (hasText) 'descriptionFormat': instructions.formatJson,
        'dueDate': formatApiDate(draft.dueDate!),
        'fileIds': fileIds,
      };
      return id == null
          ? _client.post<dynamic>('assignments', data: data)
          : _client.put<dynamic>('assignments/$id', data: data);
    });
  }

  Future<void> delete(String id) => _client.delete<dynamic>('assignments/$id');
}
