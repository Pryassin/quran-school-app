import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../../core/network/api_error.dart';
import '../../core/network/file_repository.dart';
import '../models/homework_draft.dart';
import '../models/homework_exception.dart';

extension HomeworkFiles on FileRepository {
  /// Uploads the files of [draft], then calls [send] with the ids of all its
  /// files. Files in [uploadedIds] are not uploaded again, and new ones are
  /// added to it. Throws a [HomeworkException] if something could not be sent.
  Future<void> sendHomework(
    HomeworkDraft draft,
    Map<XFile, String> uploadedIds,
    Future<void> Function(List<String> fileIds) send,
  ) async {
    final pdf = draft.pdf;
    try {
      await send([
        for (final file in draft.sentFiles) file.id,
        for (final file in [?pdf?.file, ...draft.photos])
          uploadedIds[file] ??= await upload(
            file,
            // The picker can give the PDF a temporary name.
            name: identical(file, pdf?.file) ? pdf!.name : null,
          ),
      ]);
    } on DioException catch (error) {
      // The files are gone from the backend, so they have to be sent again.
      if (error.code?.endsWith('.InvalidFiles') ?? false) uploadedIds.clear();
      throw HomeworkException.from(error);
    }
  }
}
