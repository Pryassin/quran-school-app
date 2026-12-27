import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/session_storage.dart';
import '../../../shared/models/user_session.dart';
import '../data/auth_repository.dart';

/// The logged in user, or null when nobody is logged in.
final sessionProvider = AsyncNotifierProvider<SessionNotifier, UserSession?>(
  SessionNotifier.new,
);

/// Changes with each login, unlike the other details of the session.
final sessionTokenProvider = Provider<String?>(
  (ref) => ref.watch(sessionProvider.select((session) => session.value?.token)),
);

class SessionNotifier extends AsyncNotifier<UserSession?> {
  bool _hasExpired = false;

  /// Whether the user was logged out because the session was too old.
  bool get hasExpired => _hasExpired;

  /// Restores the saved session, unless it is too old or cannot be read.
  @override
  Future<UserSession?> build() async {
    final storage = ref.watch(sessionStorageProvider);
    try {
      final session = await storage.read();
      if (session == null || !session.isExpired) return session;
      _hasExpired = true;
    } catch (_) {
      // Damaged data: the user logs in again.
    }
    await _clear(storage);
    return null;
  }

  /// Throws a [LoginException] if the user cannot be logged in.
  Future<void> login(String username, String password) async {
    final session = await ref
        .read(authRepositoryProvider)
        .login(username, password);
    try {
      await ref.read(sessionStorageProvider).save(session);
    } catch (_) {
      // The user can still use the app, but logs in again next time.
    }
    _hasExpired = false;
    state = AsyncData(session);
  }

  Future<void> logout() async {
    await _clear(ref.read(sessionStorageProvider));
    _hasExpired = false;
    state = const AsyncData(null);
  }

  /// Called when the backend no longer accepts the session.
  Future<void> expire() async {
    _hasExpired = true;
    state = const AsyncData(null);
    await _clear(ref.read(sessionStorageProvider));
  }

  Future<void> _clear(SessionStorage storage) async {
    try {
      await storage.clear();
    } catch (_) {
      // Nothing more can be done if the phone's storage does not work.
    }
  }
}
