import 'dart:convert';

/// The logged in user, with the token that proves it to the backend.
class UserSession {
  static const studentRole = 'Student';
  static const teacherRole = 'Teacher';
  static const parentRole = 'Parent';

  final String token;
  final String username;
  final String fullName;
  final String role;

  /// Gets a new token when it is too old. Null if the user must log in then.
  final String? refreshToken;

  const UserSession({
    required this.token,
    required this.username,
    required this.fullName,
    required this.role,
    this.refreshToken,
  });

  factory UserSession.fromJson(Map<String, dynamic> json) => UserSession(
    token: json['token'] as String,
    username: json['username'] as String,
    fullName: json['fullName'] as String,
    role: json['role'] as String,
    refreshToken: json['refreshToken'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'token': token,
    'username': username,
    'fullName': fullName,
    'role': role,
    'refreshToken': ?refreshToken,
  };

  /// Different for each login, but not for each new token.
  String get loginId => refreshToken ?? token;

  /// Path of the user's Home tab. Null for roles without screens.
  // TODO: Add the admin app
  String? get homePath => switch (role) {
    studentRole => '/student',
    teacherRole => '/teacher',
    parentRole => '/parent',
    _ => null,
  };

  /// Whether the backend would refuse the token because it is too old.
  /// Throws a [FormatException] if the token cannot be read.
  bool get isExpired {
    final parts = token.split('.');
    if (parts.length != 3) throw const FormatException('Not a valid token');
    final payload = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    );
    if (payload case {'exp': final int seconds}) {
      final expiry = DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
      return !DateTime.now().isBefore(expiry);
    }
    throw const FormatException('The token has no expiry time');
  }
}
