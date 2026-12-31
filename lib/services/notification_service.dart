// Nama: Made Dwi Sulaksana
// NIM: 2415051047

import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../app_keys.dart';
import '../firebase_options.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  debugPrint('[BACKGROUND] ${message.notification?.title}');
  debugPrint('[BACKGROUND] ${message.notification?.body}');
}

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<RemoteMessage>? _openedAppSubscription;
  StreamSubscription<String>? _tokenRefreshSubscription;

  Future<String?> getToken() async {
    try {
      if (!await _messaging.isSupported()) {
        debugPrint(
          'FCM Token: null (FCM not supported on this platform/browser)',
        );
        return null;
      }

      final token = await _messaging.getToken();
      debugPrint('FCM Token: $token');
      return token;
    } catch (error) {
      debugPrint('FCM token error: $error');
      return null;
    }
  }

  void listenTokenRefresh(void Function(String token) onRefresh) {
    _tokenRefreshSubscription ??= _messaging.onTokenRefresh.listen((newToken) {
      debugPrint('FCM Token diperbarui');
      onRefresh(newToken);
    });
  }

  Future<AuthorizationStatus> requestPermission() async {
    try {
      final supported = await _messaging.isSupported();
      if (!supported) {
        debugPrint(
          'Notification permission: notDetermined '
          '(FCM not supported on this platform/browser)',
        );
        return AuthorizationStatus.notDetermined;
      }

      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      debugPrint(
        'Notification permission: '
        '${settings.authorizationStatus.name}',
      );
      return settings.authorizationStatus;
    } catch (error) {
      debugPrint('Notification permission error: $error');
      return AuthorizationStatus.notDetermined;
    }
  }

  Future<void> init() async {
    await requestPermission();

    bool supported;
    try {
      supported = await _messaging.isSupported();
    } catch (error) {
      debugPrint('[FCM] Listener check failed: $error');
      return;
    }

    if (!supported) {
      debugPrint(
        '[FCM] Listener skipped (not supported on this platform/browser).',
      );
      return;
    }

    await getToken();
    listenTokenRefresh(
      (newToken) => debugPrint('New token ready to sync'),
    );

    try {
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    } catch (error) {
      debugPrint('Foreground notification options failed: $error');
    }

    _foregroundSubscription ??= FirebaseMessaging.onMessage.listen(
      _handleForegroundMessage,
    );
    _openedAppSubscription ??= FirebaseMessaging.onMessageOpenedApp.listen(
      _handleOpenedMessage,
    );

    try {
      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        _handleOpenedMessage(initialMessage);
      }
    } catch (error) {
      debugPrint('Initial FCM message error: $error');
    }
  }

  void _handleForegroundMessage(RemoteMessage message) {
    final title = message.notification?.title;
    final body = message.notification?.body;

    debugPrint('[FOREGROUND] Notification received');
    debugPrint('[FOREGROUND] title: $title');
    debugPrint('[FOREGROUND] body: $body');
    debugPrint('[FOREGROUND] data: ${message.data}');

    final content = [title, body]
        .where((part) => part != null && part.isNotEmpty)
        .join('\n');
    messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(
          content.isNotEmpty
              ? content
              : message.data.isNotEmpty
              ? message.data.toString()
              : 'Notifikasi baru',
        ),
      ),
    );
  }

  void _handleOpenedMessage(RemoteMessage message) {
    debugPrint('[OPENED] Notification tapped: ${message.messageId}');
    debugPrint('[OPENED] data: ${message.data}');
  }
}
