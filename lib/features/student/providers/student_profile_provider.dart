import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_error.dart';
import '../../../core/network/file_repository.dart';
import '../../../shared/models/user_profile.dart';
import '../../auth/providers/session_provider.dart';
import '../data/student_profile_repository.dart';

final studentProfileRepositoryProvider = Provider(
  (ref) => StudentProfileRepository(ref.watch(apiClientProvider)),
);

/// Opens the phone's camera or gallery. Null when nothing was chosen.
typedef ProfilePhotoPicker = Future<XFile?> Function(ImageSource source);

final profilePhotoPickerProvider = Provider<ProfilePhotoPicker>(
  (ref) =>
      (source) => ImagePicker().pickImage(
        source: source,
        // Enough for the avatar, and quick to upload.
        maxWidth: 800,
        maxHeight: 800,
        preferredCameraDevice: CameraDevice.front,
        requestFullMetadata: false,
      ),
);

/// The student's profile, loaded again for each login and without automatic
/// retries, like the assignments.
final studentProfileProvider =
    AsyncNotifierProvider<StudentProfileNotifier, UserProfile>(
      StudentProfileNotifier.new,
      retry: (_, _) => null,
    );

/// The changes throw when they fail, and keep the profile as it was.
class StudentProfileNotifier extends AsyncNotifier<UserProfile> {
  StudentProfileRepository get _repository =>
      ref.read(studentProfileRepositoryProvider);

  @override
  Future<UserProfile> build() async {
    if (ref.watch(sessionTokenProvider) == null) return const UserProfile();
    try {
      return await ref.watch(studentProfileRepositoryProvider).getProfile();
    } on DioException catch (error) {
      // The school deleted the account.
      if (error.code == 'User.NotFound') {
        await ref.read(sessionProvider.notifier).expire();
      }
      rethrow;
    }
  }

  Future<void> updateContact({
    required String email,
    required String phoneNumber,
    required String address,
  }) => _change(
    () => _repository.updateContact(
      email: email,
      phoneNumber: phoneNumber,
      address: address,
    ),
  );

  Future<void> uploadPhoto(XFile photo) => _change(() async {
    final id = await ref.read(fileRepositoryProvider).upload(photo);
    await _repository.setPhoto(id);
  });

  Future<void> removePhoto() => _change(() => _repository.setPhoto(null));

  Future<void> requestDeletion() => _change(_repository.requestDeletion);

  Future<void> cancelDeletion() => _change(_repository.cancelDeletion);

  /// Runs [save], then shows the profile as the backend saved it.
  Future<void> _change(Future<void> Function() save) async {
    await save();
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // It was saved. The screen offers to load it again.
    }
  }
}
