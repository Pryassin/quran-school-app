import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/session_storage.dart';
import '../../../shared/models/user_session.dart';
import '../data/auth_repository.dart';

/// The logged in user, or null when nobody is logged in.
final sessionProvider = AsyncNotifierProvider<SessionNotifier, UserSession?>(
  SessionNotifier.new,
);

/// Changes with each login, unlike the token and the other details.
final loginIdProvider = Provider<String?>(
  (ref) =>
      ref.watch(sessionProvider.select((session) => session.value?.loginId)),
);

class SessionNotifier extends AsyncNotifier<UserSession?> {
  bool _hasExpired = false;
  Future<void>? _renewal;

  /// Whether the user was logged out because the session was too old.
  bool get hasExpired => _hasExpired;

  /// Restores the saved session, unless it cannot be read, or is too old and
  /// cannot be renewed.
  @override
  Future<UserSession?> build() async {
    final storage = ref.watch(sessionStorageProvider);
    try {
      final session = await storage.read();
      if (session == null ||
          !session.isExpired ||
          session.refreshToken != null) {
        return session;
      }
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
    final refreshToken = state.value?.refreshToken;
    await _clear(ref.read(sessionStorageProvider));
    _hasExpired = false;
    state = const AsyncData(null);
    if (refreshToken == null) return;
    try {
      await ref.read(authRepositoryProvider).logout(refreshToken);
    } catch (_) {
      // Without internet. This phone has forgotten it anyway.
    }
  }

  /// Gets a new token, or logs the user out if the backend refuses it. Several
  /// requests can ask for it at once. Throws if the backend does not answer.
  Future<void> renew() =>
      _renewal ??= _renew().whenComplete(() => _renewal = null);

  Future<void> _renew() async {
    final old = state.value;
    if (old == null) return;
    final refreshToken = old.refreshToken;
    final session = refreshToken == null
        ? null
        : await ref.read(authRepositoryProvider).refresh(refreshToken);
    // The user logged out in the meantime.
    if (state.value?.loginId != old.loginId) return;
    if (session == null) return expire();
    state = AsyncData(session);
    try {
      await ref.read(sessionStorageProvider).save(session);
    } catch (_) {
      // The saved session still works: it is renewed again next time.
    }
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
