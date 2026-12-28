import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_error.dart';
import '../../../shared/models/user_session.dart';

enum LoginFailure {
  wrongCredentials,
  noConnection,
  tooManyTries,
  blocked,

  /// A parent of the student does not agree.
  noAgreement,
  unknown,
}

class LoginException implements Exception {
  final LoginFailure failure;

  const LoginException(this.failure);

  @override
  String toString() => 'LoginException: ${failure.name}';
}

class AuthRepository {
  final Dio _client;

  const AuthRepository(this._client);

  /// Throws a [LoginException] if the user cannot be logged in.
  Future<UserSession> login(String username, String password) async {
    try {
      final response = await _client.post<Map<String, dynamic>>(
        'auth/login',
        data: {
          'username': username,
          'password': password,
          'staySignedIn': true,
        },
      );
      return UserSession.fromJson(response.data!);
    } on DioException catch (error) {
      throw LoginException(_failureOf(error));
    } on TypeError {
      // The answer does not have the expected fields.
      throw const LoginException(LoginFailure.unknown);
    }
  }

  /// A new token for the same login. Null if the backend refuses it, so the
  /// user must log in again. Throws a [DioException] if there is no answer.
  Future<UserSession?> refresh(String refreshToken) async {
    try {
      final response = await _client.post<Map<String, dynamic>>(
        'auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      return UserSession.fromJson(response.data!);
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) return null;
      rethrow;
    }
  }

  /// Makes [refreshToken] useless.
  Future<void> logout(String refreshToken) =>
      _client.post<void>('auth/logout', data: {'refreshToken': refreshToken});

  static LoginFailure _failureOf(DioException error) {
    if (error.isConnectionProblem) return LoginFailure.noConnection;
    if (error.code == 'Auth.TooManyAttempts') return LoginFailure.blocked;
    if (error.code == 'Auth.NoAgreement') return LoginFailure.noAgreement;
    return switch (error.response?.statusCode) {
      401 => LoginFailure.wrongCredentials,
      429 => LoginFailure.tooManyTries,
      _ => LoginFailure.unknown,
    };
  }
}

final authRepositoryProvider = Provider(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);
