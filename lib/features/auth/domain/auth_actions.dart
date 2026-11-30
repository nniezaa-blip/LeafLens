import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lextari/features/auth/providers/auth_providers.dart';
import 'package:lextari/features/notifications/providers/push_providers.dart';

final authActionsProvider = Provider<AuthActions>((ref) {
  return AuthActions(ref);
});

class AuthActions {
  AuthActions(this._ref);
  final Ref _ref;

  Future<void> login(String email, String password) {
    return _ref.read(authRepositoryProvider).login(email, password);
  }

  Future<void> register(String email, String password) {
    return _ref.read(authRepositoryProvider).register(email, password);
  }

  Future<bool> signInWithGoogle() {
    return _ref.read(authRepositoryProvider).signInWithGoogle();
  }

  Future<void> logout() async {
    final pushToken = _ref.read(pushTokenProvider);
    if (pushToken != null) {
      try {
        await _ref.read(pushApiProvider).unregisterToken(pushToken);
      } on Object catch (error) {
        debugPrint('Push token unregister failed: $error');
      }
      _ref.read(pushTokenProvider.notifier).token = null;
    }
    await _ref.read(authRepositoryProvider).logout();
  }
}
