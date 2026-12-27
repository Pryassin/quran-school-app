/// Details of the logged in user. Contact details are empty when not set.
class UserProfile {
  final String email;
  final String phoneNumber;
  final String address;
  final String? photoId;

  /// Whether the user asked to delete the account, and the school did not
  /// answer yet.
  final bool isDeletionRequested;

  const UserProfile({
    this.email = '',
    this.phoneNumber = '',
    this.address = '',
    this.photoId,
    this.isDeletionRequested = false,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    email: json['email'] as String? ?? '',
    phoneNumber: json['phoneNumber'] as String? ?? '',
    address: json['address'] as String? ?? '',
    photoId: json['photoId'] as String?,
    isDeletionRequested: json['deletionRequestedAt'] != null,
  );
}
