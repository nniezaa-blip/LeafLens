import 'package:lextari/core/network/api_client.dart';
import 'package:lextari/core/network/api_endpoints.dart';

/// Registers and unregisters FCM tokens for the signed-in user.
class PushApi {
  /// Creates a [PushApi] over the shared [ApiClient].
  PushApi(this._client);

  final ApiClient _client;

  /// Stores the current Android FCM token.
  Future<void> registerToken(String token) async {
    await _client.post(
      ApiEndpoints.pushTokens,
      body: <String, dynamic>{'token': token, 'platform': 'android'},
    );
  }

  /// Removes a token, for example before logout.
  Future<void> unregisterToken(String token) async {
    await _client.delete(
      ApiEndpoints.pushTokens,
      body: <String, dynamic>{'token': token},
    );
  }

  /// Enables or pauses plant alerts on the server.
  Future<void> setEnabled({required bool enabled}) async {
    await _client.put(
      ApiEndpoints.pushPreferences,
      body: <String, dynamic>{'enabled': enabled},
    );
  }
}
