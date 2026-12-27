import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/session_storage.dart';
import '../../../shared/models/user_session.dart';
import '../data/auth_repository.dart';

/// The logged in user, or null when nobody is logged in.
final sessionProvider = AsyncNotifierProvider<SessionNotifier, UserSession?>(
  SessionNotifier.new,
);

class SessionNotifier extends AsyncNotifier<UserSession?> {
  /// Restores the saved session, unless it is too old or cannot be read.
  @override
  Future<UserSession?> build() async {
    final storage = ref.watch(sessionStorageProvider);
    try {
      final session = await storage.read();
      if (session == null || !session.isExpired) return session;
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
    state = AsyncData(session);
  }

  Future<void> logout() async {
    await _clear(ref.read(sessionStorageProvider));
    state = const AsyncData(null);
  }

  Future<void> _clear(SessionStorage storage) async {
    try {
      await storage.clear();
    } catch (_) {
      // Nothing more can be done if the phone's storage does not work.
    }
  }
}
