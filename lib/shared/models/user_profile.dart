/// Contact details of the logged in user. Empty when not set.
class UserProfile {
  final String email;
  final String phoneNumber;
  final String address;
  final String? photoId;

  const UserProfile({
    this.email = '',
    this.phoneNumber = '',
    this.address = '',
    this.photoId,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    email: json['email'] as String? ?? '',
    phoneNumber: json['phoneNumber'] as String? ?? '',
    address: json['address'] as String? ?? '',
    photoId: json['photoId'] as String?,
  );
}
