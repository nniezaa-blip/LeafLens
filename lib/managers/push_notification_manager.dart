import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lextari/app/router/app_router.dart';
import 'package:lextari/features/auth/domain/auth_session.dart';
import 'package:lextari/features/auth/providers/auth_providers.dart';
import 'package:lextari/features/notifications/providers/push_providers.dart';
import 'package:lextari/features/settings/providers/settings_providers.dart';
import 'package:lextari/widgets/notifications/notification_service.dart';

/// Registers the Android FCM token, keeps it in sync with the session, and
/// routes notification taps into the app.
class PushNotificationManager extends ConsumerStatefulWidget {
  /// Creates a [PushNotificationManager].
  const PushNotificationManager({required this.child, super.key});

  /// App content below the manager.
  final Widget child;

  @override
  ConsumerState<PushNotificationManager> createState() =>
      _PushNotificationManagerState();
}

class _PushNotificationManagerState
    extends ConsumerState<PushNotificationManager> {
  StreamSubscription<RemoteMessage>? _foregroundMessages;
  StreamSubscription<RemoteMessage>? _openedMessages;
  StreamSubscription<String>? _tokenRefresh;
  String? _token;
  String? _userId;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    unawaited(_foregroundMessages?.cancel());
    unawaited(_openedMessages?.cancel());
    unawaited(_tokenRefresh?.cancel());
    super.dispose();
  }

  Future<void> _start() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    if (Firebase.apps.isEmpty) return;
    _foregroundMessages = FirebaseMessaging.onMessage.listen(_showInApp);
    _openedMessages = FirebaseMessaging.onMessageOpenedApp.listen(_openRoute);
    _tokenRefresh = FirebaseMessaging.instance.onTokenRefresh.listen(
      _refreshToken,
    );
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openRoute(initial));
    }
    _started = true;
    await _syncSession(ref.read(authSessionProvider).value);
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(authSessionProvider, (_, next) {
        unawaited(_syncSession(next.value));
      })
      ..listen(settingsPreferencesProvider, (_, next) {
        unawaited(_syncPreference(next.pauseNotifications));
      });
    return widget.child;
  }

  Future<void> _syncSession(AuthSession? session) async {
    if (!_started) return;
    final userId = session?.user.id;
    if (userId == _userId) return;
    _userId = userId;
    if (userId == null) {
      _token = null;
      ref.read(pushTokenProvider.notifier).token = null;
      return;
    }
    try {
      final settings = await FirebaseMessaging.instance.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        return;
      }
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) return;
      _token = token;
      ref.read(pushTokenProvider.notifier).token = token;
      await ref.read(pushApiProvider).registerToken(token);
      await _syncPreference(
        ref.read(settingsPreferencesProvider).pauseNotifications,
      );
    } on Object catch (error) {
      debugPrint('Push registration failed: $error');
    }
  }

  Future<void> _refreshToken(String token) async {
    _token = token;
    ref.read(pushTokenProvider.notifier).token = token;
    if (ref.read(authSessionProvider).value == null) return;
    try {
      await ref.read(pushApiProvider).registerToken(token);
    } on Object catch (error) {
      debugPrint('Push token refresh failed: $error');
    }
  }

  Future<void> _syncPreference(bool paused) async {
    if (!_started || _token == null) return;
    if (ref.read(authSessionProvider).value == null) return;
    try {
      await ref.read(pushApiProvider).setEnabled(enabled: !paused);
    } on Object catch (error) {
      debugPrint('Push preference sync failed: $error');
    }
  }

  void _showInApp(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;
    NotificationService.warning(
      notification.title ?? 'Lextari',
      description: notification.body,
    );
  }

  void _openRoute(RemoteMessage message) {
    final route = message.data['route']?.toString();
    if (route == null || route.isEmpty) return;
    ref.read(AppRouter.provider).go(route);
  }
}
