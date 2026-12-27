import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../shared/models/user_session.dart';

/// Keeps the session in the phone's encrypted storage. The password is never
/// saved.
class SessionStorage {
  static const _key = 'session';

  final FlutterSecureStorage _storage;

  const SessionStorage(this._storage);

  Future<UserSession?> read() async {
    final json = await _storage.read(key: _key);
    if (json == null) return null;
    return UserSession.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  Future<void> save(UserSession session) =>
      _storage.write(key: _key, value: jsonEncode(session.toJson()));

  Future<void> clear() => _storage.delete(key: _key);
}

final sessionStorageProvider = Provider(
  (ref) => const SessionStorage(FlutterSecureStorage()),
);
