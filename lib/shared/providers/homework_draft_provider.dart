import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/network/file_repository.dart';
import '../../features/auth/providers/session_provider.dart';
import '../models/homework_draft.dart';
import '../models/homework_exception.dart';
import '../models/submitted_file.dart';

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
/// so leaving the screen does not lose the work. It also survives an expired
/// session, but not another person logging in.
final homeworkDraftProvider =
    NotifierProvider.family<HomeworkDraftNotifier, HomeworkDraft, String>(
      HomeworkDraftNotifier.new,
    );

/// The last person who logged in.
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
  /// Limit of the backend.
  static const _maxFiles = 20;

  /// The id of the draft. Every assignment has its own.
  final String id;

  HomeworkDraftNotifier(this.id);

  /// Files that arrived already, with their id. Trying again after a failure
  /// does not send them twice.
  final _uploadedIds = Map<XFile, String>.identity();

  @override
  HomeworkDraft build() {
    ref.watch(_draftOwnerProvider);
    _uploadedIds.clear();
    return const HomeworkDraft();
  }

  /// Replaces everything, to change an assignment that was sent before.
  void start(HomeworkDraft draft) => state = draft;

  void setAnswer(WrittenAnswer answer) =>
      state = state.copyWith(answer: answer);

  void setGroup(String groupId) => state = state.copyWith(groupId: groupId);

  void setDueDate(DateTime dueDate) => state = state.copyWith(dueDate: dueDate);

  Future<void> addPhotos() async {
    final photos = await ref.read(homeworkPickerProvider).pickPhotos();
    if (photos.isEmpty) return;
    _setFiles(state.copyWith(photos: [...state.photos, ...photos]));
  }

  void removePhoto(XFile photo) => state = state.copyWith(
    photos: [
      for (final item in state.photos)
        if (!identical(item, photo)) item,
    ],
  );

  Future<void> choosePdf() async {
    final pdf = await ref.read(homeworkPickerProvider).pickPdf();
    if (pdf == null) return;
    if (pdf.sizeInBytes > FileRepository.maxFileSize) {
      throw const HomeworkException(HomeworkFailure.fileTooLarge);
    }
    _setFiles(state.copyWith(pdf: () => pdf));
  }

  void removePdf() => state = state.copyWith(pdf: () => null);

  void removeSentFile(SubmittedFile file) => state = state.copyWith(
    sentFiles: [
      for (final item in state.sentFiles)
        if (item.id != file.id) item,
    ],
  );

  /// Sends the draft with [send], then empties it. Keeps it if that fails.
  Future<void> submit(
    Future<void> Function(HomeworkDraft draft, Map<XFile, String> uploadedIds)
    send,
  ) async {
    await send(state, _uploadedIds);
    _uploadedIds.clear();
    state = const HomeworkDraft();
  }

  void _setFiles(HomeworkDraft draft) {
    if (draft.fileCount > _maxFiles) {
      throw const HomeworkException(HomeworkFailure.tooManyFiles);
    }
    state = draft;
  }
}
