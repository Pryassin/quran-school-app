import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_school_app/core/network/api_client.dart';
import 'package:quran_school_app/core/network/api_error.dart';
import 'package:quran_school_app/features/auth/providers/session_provider.dart';

String _token(String name, Duration validFor) {
  final expiry = DateTime.now().add(validFor).millisecondsSinceEpoch ~/ 1000;
  final payload = base64Url.encode(utf8.encode(jsonEncode({'exp': expiry})));
  return '$name.$payload.signature';
}

final _oldToken = _token('old', const Duration(hours: -1));
final _newToken = _token('new', const Duration(hours: 8));

/// Accepts only [accepted], and gives it to whoever has the refresh token.
class _Backend implements HttpClientAdapter {
  String accepted = _newToken;
  bool isRefreshAccepted = true;
  bool isOnline = true;
  final requests = <String>[];
  final bodies = <String>[];

  int count(String path) => requests.where((item) => item == path).length;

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
    requests.add(options.path);
    bodies.add(utf8.decode(bytes));
    final isAuth = options.path.startsWith('auth/');
    if (isAuth && !isOnline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    final isAccepted = isAuth
        ? isRefreshAccepted
        : options.headers['Authorization'] == 'Bearer $accepted';
    return ResponseBody.fromString(
      jsonEncode(
        isAuth
            ? {
                'token': _newToken,
                'username': 'amine',
                'fullName': 'Amine Sample',
                'role': 'Student',
                'refreshToken': 'refresh',
              }
            : <Object?>[],
      ),
      isAccepted ? 200 : 401,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Backend backend;
  late ProviderContainer container;
  late Dio client;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({
      'session': jsonEncode({
        'token': _oldToken,
        'username': 'amine',
        'fullName': 'Amine Sample',
        'role': 'Student',
        'refreshToken': 'refresh',
      }),
    });
    backend = _Backend();
    container = ProviderContainer();
    addTearDown(container.dispose);
    client = container.read(apiClientProvider)..httpClientAdapter = backend;
    await container.read(sessionProvider.future);
  });

  String? token() => container.read(sessionProvider).value?.token;
  Future<String?> saved() => const FlutterSecureStorage().read(key: 'session');

  test('renews an old session once, for all requests', () async {
    final logins = <String?>[];
    container.listen(loginIdProvider, (_, id) => logins.add(id));

    await Future.wait([client.get<void>('news'), client.get<void>('lessons')]);
    expect(token(), _newToken);
    expect(await saved(), contains(_newToken));
    expect(backend.count('auth/refresh'), 1);
    expect(backend.count('news'), 2);
    // Otherwise every screen would load again.
    await container.pump();
    expect(logins, isEmpty);
  });

  test('sends a file again after the renewal', () async {
    await client.post<void>(
      'files/upload',
      data: FormData.fromMap({'file': MultipartFile.fromString('homework')}),
    );
    expect(backend.count('files/upload'), 2);
    expect(backend.bodies.last, contains('homework'));
  });

  test('logs out when the school ended the session', () async {
    backend.isRefreshAccepted = false;
    await expectLater(client.get<void>('news'), throwsA(isA<DioException>()));
    expect(token(), isNull);
    expect(await saved(), isNull);
    expect(container.read(sessionProvider.notifier).hasExpired, isTrue);
  });

  test('stops when the new token is refused too', () async {
    backend.accepted = 'nothing';
    await expectLater(client.get<void>('news'), throwsA(isA<DioException>()));
    expect(backend.count('auth/refresh'), 1);
    expect(token(), isNull);
  });

  test('stays logged in without internet', () async {
    backend.isOnline = false;
    await expectLater(
      client.get<void>('news'),
      throwsA(
        isA<DioException>().having(
          (e) => e.isConnectionProblem,
          'offline',
          true,
        ),
      ),
    );
    expect(token(), _oldToken);

    backend.isOnline = true;
    await client.get<void>('news');
    expect(token(), _newToken);
  });

  test('ends the login at the school, also without internet', () async {
    await container.read(sessionProvider.notifier).logout();
    expect(backend.requests, ['auth/logout']);
    expect(backend.bodies.last, contains('refresh'));

    backend.isOnline = false;
    await container.read(sessionProvider.notifier).logout();
    expect(await saved(), isNull);
  });
}
