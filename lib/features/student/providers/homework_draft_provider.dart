import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../shared/models/homework_draft.dart';
import '../../auth/providers/session_provider.dart';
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
/// so leaving the screen does not lose the student's work. Logging out clears
/// it.
final homeworkDraftProvider =
    NotifierProvider.family<HomeworkDraftNotifier, HomeworkDraft, String>(
      HomeworkDraftNotifier.new,
    );

class HomeworkDraftNotifier extends Notifier<HomeworkDraft> {
  final String assignmentId;

  HomeworkDraftNotifier(this.assignmentId);

  @override
  HomeworkDraft build() {
    ref.watch(sessionProvider);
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
    _setPhotos([...state.photos, ...photos]);
  }

  void removePhoto(XFile photo) => _setPhotos([
    for (final item in state.photos)
      if (!identical(item, photo)) item,
  ]);

  Future<void> choosePdf() async {
    final pdf = await ref.read(homeworkPickerProvider).pickPdf();
    if (pdf != null) _setPdf(pdf);
  }

  void removePdf() => _setPdf(null);

  /// Sends the homework, then reloads the assignments so this one shows as
  /// submitted. The draft is kept if sending fails.
  Future<void> submit() async {
    await ref
        .read(studentAssignmentsRepositoryProvider)
        .submitHomework(assignmentId, state);
    state = const HomeworkDraft();
    ref.invalidate(studentAssignmentsProvider);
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
