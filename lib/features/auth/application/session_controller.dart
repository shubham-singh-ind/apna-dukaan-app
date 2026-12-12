import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers.dart';
import '../data/auth_repository.dart';
import '../domain/owner.dart';

sealed class Session {
  const Session();
}

class SignedOut extends Session {
  const SignedOut({this.expired = false});

  /// True when we were signed out because the token stopped working
  /// (password changed elsewhere, account disabled, expiry).
  final bool expired;
}

class SignedIn extends Session {
  const SignedIn(this.owner);
  final Owner owner;
}

/// Single source of truth for "who is signed in". The router redirects on it.
///
/// * loading → splash, error (e.g. offline at startup) → splash with Retry
/// * [SignedOut] → login, [SignedIn] → the app
class SessionController extends AsyncNotifier<Session> {
  @override
  Future<Session> build() async {
    final token = await ref.read(tokenStorageProvider).read();
    if (token == null) return const SignedOut();
    try {
      return SignedIn(await ref.read(authRepositoryProvider).me());
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await ref.read(tokenStorageProvider).clear();
        return const SignedOut(expired: true);
      }
      rethrow; // network/server error → splash shows Retry
    }
  }

  /// Throws [ApiException] on failure (shown on the login screen); the session
  /// state only changes on success.
  Future<void> signIn(String username, String password) async {
    final result = await ref.read(authRepositoryProvider).login(username, password);
    await ref.read(tokenStorageProvider).write(result.token);
    state = AsyncData(SignedIn(result.owner));
  }

  Future<void> signOut({bool expired = false}) async {
    await ref.read(tokenStorageProvider).clear();
    state = AsyncData(SignedOut(expired: expired));
  }

  /// After a password change the server issues a new token for this device.
  Future<void> replaceToken(String token) => ref.read(tokenStorageProvider).write(token);

  void handleUnauthorized() {
    if (state.value is SignedIn) signOut(expired: true);
  }

  Future<void> retry() async {
    state = const AsyncLoading();
    ref.invalidateSelf();
    await future;
  }
}

final sessionProvider = AsyncNotifierProvider<SessionController, Session>(SessionController.new);

/// The signed-in owner, or null.
final currentOwnerProvider = Provider<Owner?>((ref) {
  final session = ref.watch(sessionProvider).value;
  return session is SignedIn ? session.owner : null;
});
