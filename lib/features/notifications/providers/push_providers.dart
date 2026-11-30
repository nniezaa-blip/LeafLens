import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lextari/features/auth/providers/auth_providers.dart';
import 'package:lextari/features/notifications/data/push_api.dart';

/// Push token transport for the signed-in user.
final pushApiProvider = Provider<PushApi>((ref) {
  return PushApi(ref.watch(apiClientProvider));
});

/// The FCM token currently registered by this device.
final pushTokenProvider = NotifierProvider<PushTokenNotifier, String?>(
  PushTokenNotifier.new,
);

/// Holds the active FCM token so logout can unregister it before the session
/// is cleared.
class PushTokenNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  /// The active token, if any.
  String? get token => state;

  /// Sets or clears the active token.
  set token(String? value) => state = value;
}
