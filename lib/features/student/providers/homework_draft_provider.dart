import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/network/file_repository.dart';
import '../../../shared/models/homework_draft.dart';
import '../../auth/providers/session_provider.dart';
import '../data/student_assignments_repository.dart';
import 'student_assignments_provider.dart';

/// Opens the phone's photo and file pickers.
class HomeworkPicker {
  const HomeworkPicker();

  /// Large photos are scaled down, which keeps the upload small.
  Future<List<XFile>> pickPhotos() => ImagePicker().pickMultiImage(
    maxWidth: 2048,
    maxHeight: 2048,
    requestFullMetadata: false,
  );

  Future<HomeworkPdf?> pickPdf() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (file == null) return null;
    return HomeworkPdf(
      name: file.name,
      sizeInBytes: await file.length() ?? 0,
      file: file.xFile,
    );
  }
}

final homeworkPickerProvider = Provider((ref) => const HomeworkPicker());

/// The unsent homework of one assignment. It is kept while the app is open,
/// so leaving the screen does not lose the student's work. It also survives an
/// expired session, but not another student logging in.
final homeworkDraftProvider =
    NotifierProvider.family<HomeworkDraftNotifier, HomeworkDraft, String>(
      HomeworkDraftNotifier.new,
    );

/// The last student who logged in.
final _draftOwnerProvider = NotifierProvider<_DraftOwner, String?>(
  _DraftOwner.new,
);

class _DraftOwner extends Notifier<String?> {
  @override
  String? build() {
    ref.listen(sessionProvider, (_, session) {
      final username = session.value?.username;
      if (username != null) state = username;
    });
    return ref.read(sessionProvider).value?.username;
  }
}

class HomeworkDraftNotifier extends Notifier<HomeworkDraft> {
  final String assignmentId;

  HomeworkDraftNotifier(this.assignmentId);

  /// Files that arrived already, with their id. Trying again after a failure
  /// does not send them twice.
  final _uploadedIds = Map<XFile, String>.identity();

  @override
  HomeworkDraft build() {
    ref.watch(_draftOwnerProvider);
    _uploadedIds.clear();
    return const HomeworkDraft();
  }

  void setAnswer(WrittenAnswer answer) => state = HomeworkDraft(
    answer: answer,
    photos: state.photos,
    pdf: state.pdf,
  );

  Future<void> addPhotos() async {
    final photos = await ref.read(homeworkPickerProvider).pickPhotos();
    if (photos.isEmpty) return;
    _checkFileCount(state.photos.length + photos.length, state.pdf);
    _setPhotos([...state.photos, ...photos]);
  }

  void removePhoto(XFile photo) => _setPhotos([
    for (final item in state.photos)
      if (!identical(item, photo)) item,
  ]);

  Future<void> choosePdf() async {
    final pdf = await ref.read(homeworkPickerProvider).pickPdf();
    if (pdf == null) return;
    if (pdf.sizeInBytes > FileRepository.maxFileSize) {
      throw const HomeworkException(HomeworkFailure.fileTooLarge);
    }
    _checkFileCount(state.photos.length, pdf);
    _setPdf(pdf);
  }

  void removePdf() => _setPdf(null);

  /// Sends the homework, then reloads the assignments so this one shows as
  /// submitted. Throws a [HomeworkException] and keeps the draft if sending
  /// fails.
  Future<void> submit() async {
    try {
      await ref
          .read(studentAssignmentsRepositoryProvider)
          .submitHomework(assignmentId, state, _uploadedIds);
    } on HomeworkException catch (error) {
      // The assignment changed since it was loaded.
      if (error.failure == HomeworkFailure.alreadySent ||
          error.failure == HomeworkFailure.pastDue) {
        ref.invalidate(studentAssignmentsProvider);
      }
      rethrow;
    }
    _uploadedIds.clear();
    state = const HomeworkDraft();
    ref.invalidate(studentAssignmentsProvider);
  }

  static void _checkFileCount(int photoCount, HomeworkPdf? pdf) {
    final count = photoCount + (pdf == null ? 0 : 1);
    if (count > StudentAssignmentsRepository.maxFiles) {
      throw const HomeworkException(HomeworkFailure.tooManyFiles);
    }
  }

  void _setPhotos(List<XFile> photos) => state = HomeworkDraft(
    answer: state.answer,
    photos: photos,
    pdf: state.pdf,
  );

  void _setPdf(HomeworkPdf? pdf) => state = HomeworkDraft(
    answer: state.answer,
    photos: state.photos,
    pdf: pdf,
  );
}
