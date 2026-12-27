import 'package:dio/dio.dart';

import '../../../shared/models/user_profile.dart';

/// Loads and changes the profile of the logged in student.
class StudentProfileRepository {
  final Dio _client;

  const StudentProfileRepository(this._client);

  Future<UserProfile> getProfile() async {
    final response = await _client.get<Map<String, dynamic>>('profile');
    return UserProfile.fromJson(response.data!);
  }

  /// An empty value removes the detail.
  Future<void> updateContact({
    required String email,
    required String phoneNumber,
    required String address,
  }) => _client.put<dynamic>(
    'profile',
    data: {'email': email, 'phoneNumber': phoneNumber, 'address': address},
  );

  /// Uses an uploaded image as the photo, or removes the photo.
  Future<void> setPhoto(String? fileId) =>
      _client.put<dynamic>('profile/photo', data: {'fileId': fileId});

  /// Asks the school to delete the account.
  Future<void> requestDeletion() =>
      _client.post<dynamic>('profile/deletion-request');

  Future<void> cancelDeletion() =>
      _client.delete<dynamic>('profile/deletion-request');
}
