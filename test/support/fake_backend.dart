import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_school_app/core/network/api_client.dart';
import 'package:quran_school_app/features/auth/providers/session_provider.dart';

/// Answers requests like the backend, without a network.
class FakeBackend implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  final bodies = <String>[];

  /// Answers by "METHOD path": a status code and a JSON body.
  final answers = <String, (int, Object?)>{
    // Home loads the news.
    'GET news': (200, const <Object?>[]),
    'GET profile': (200, const <String, Object?>{}),
    'GET allocations/my': (200, const <Object?>[]),
    // A parent who has nothing to answer.
    'GET parents/agreements': (
      200,
      const {
        'textVersion': 1,
        'hasAnswered': true,
        'hasRefused': false,
        'children': <Object?>[],
      },
    ),
  };

  int count(String request) =>
      requests.where((item) => '${item.method} ${item.path}' == request).length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = [
      if (requestStream != null)
        await for (final part in requestStream) ...part,
    ];
    requests.add(options);
    bodies.add(utf8.decode(bytes, allowMalformed: true));
    final (status, body) = answers['${options.method} ${options.path}']!;
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// The app's providers with a logged in student, connected to [backend].
Future<ProviderContainer> logInStudent(FakeBackend backend) =>
    _logIn(backend, 'student1', 'Amine Sample', 'Student');

/// The app's providers with a logged in teacher, connected to [backend].
Future<ProviderContainer> logInTeacher(FakeBackend backend) =>
    _logIn(backend, 'teacher1', 'Dr. Mohamed Abdelli', 'Teacher');

/// The app's providers with a logged in parent, connected to [backend].
Future<ProviderContainer> logInParent(FakeBackend backend) =>
    _logIn(backend, 'parent1', 'Karim Bensalem', 'Parent');

Future<ProviderContainer> _logIn(
  FakeBackend backend,
  String username,
  String fullName,
  String role,
) async {
  final payload = base64Url.encode(
    utf8.encode(
      jsonEncode({'exp': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600}),
    ),
  );
  FlutterSecureStorage.setMockInitialValues({
    'session': jsonEncode({
      'token': 'a.$payload.b',
      'username': username,
      'fullName': fullName,
      'role': role,
    }),
  });
  final container = ProviderContainer();
  addTearDown(container.dispose);
  container.read(apiClientProvider).httpClientAdapter = backend;
  await container.read(sessionProvider.future);
  return container;
}
