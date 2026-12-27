import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/models/user_session.dart';

enum LoginFailure { wrongCredentials, noConnection, tooManyTries, unknown }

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
        data: {'username': username, 'password': password},
      );
      return UserSession.fromJson(response.data!);
    } on DioException catch (error) {
      throw LoginException(_failureOf(error));
    } on TypeError {
      // The answer does not have the expected fields.
      throw const LoginException(LoginFailure.unknown);
    }
  }

  static LoginFailure _failureOf(DioException error) => switch (error.type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => LoginFailure.noConnection,
    _ => switch (error.response?.statusCode) {
      401 => LoginFailure.wrongCredentials,
      429 => LoginFailure.tooManyTries,
      _ => LoginFailure.unknown,
    },
  };
}

final authRepositoryProvider = Provider(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);
