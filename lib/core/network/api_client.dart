import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/providers/session_provider.dart';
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
        final token = ref.read(sessionProvider).value?.token;
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        handler.next(options);
      },
      onError: (error, handler) {
        // The token is refused. An answer to an older token is ignored.
        final token = ref.read(sessionProvider).value?.token;
        if (error.response?.statusCode == 401 &&
            token != null &&
            error.requestOptions.headers['Authorization'] == 'Bearer $token') {
          ref.read(sessionProvider.notifier).expire();
        }
        handler.next(error);
      },
    ),
  );
  ref.onDispose(client.close);
  return client;
});
