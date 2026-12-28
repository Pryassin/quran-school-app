import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/providers/session_provider.dart';
import '../../shared/models/user_session.dart';
import '../config/app_config.dart';

/// Sends requests to the backend, in the name of the logged in user.
extension ApiList on Dio {
  /// Loads a list whose items are read by [fromJson].
  Future<List<T>> getList<T>(
    String path,
    T Function(Map<String, dynamic> json) fromJson,
  ) async {
    final response = await get<List<dynamic>>(path);
    return [
      for (final item in response.data!) fromJson(item as Map<String, dynamic>),
    ];
  }
}

const _loginId = 'loginId';
const _isRepeated = 'isRepeated';

final apiClientProvider = Provider<Dio>((ref) {
  final client = Dio(
    BaseOptions(
      baseUrl: '${AppConfig.apiBaseUrl}/api/',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );
  client.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final session = ref.read(sessionProvider).value;
        if (session != null && !options.path.startsWith('auth/')) {
          options.headers['Authorization'] = 'Bearer ${session.token}';
          options.extra[_loginId] = session.loginId;
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final options = error.requestOptions;
        UserSession? session() => ref.read(sessionProvider).value;
        // An answer to somebody who logged out is ignored.
        bool isSameLogin() =>
            session() != null && options.extra[_loginId] == session()!.loginId;
        if (error.response?.statusCode != 401 || !isSameLogin()) {
          return handler.next(error);
        }
        try {
          // The token is refused, unless another request already got a new one.
          if (options.headers['Authorization'] ==
              'Bearer ${session()!.token}') {
            // A new token was refused too.
            if (options.extra[_isRepeated] == true) {
              await ref.read(sessionProvider.notifier).expire();
              return handler.next(error);
            }
            await ref.read(sessionProvider.notifier).renew();
          }
          if (!isSameLogin()) return handler.next(error);
          options.extra[_isRepeated] = true;
          // A form can be sent only once.
          final data = options.data;
          if (data is FormData) options.data = data.clone();
          handler.resolve(await client.fetch<dynamic>(options));
        } catch (failure) {
          handler.next(failure is DioException ? failure : error);
        }
      },
    ),
  );
  ref.onDispose(client.close);
  return client;
});
