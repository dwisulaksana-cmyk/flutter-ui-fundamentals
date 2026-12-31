// Nama: Made Dwi Sulaksana
// NIM: 2415051047

import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../app_keys.dart';

class FcmService {
  FcmService._();

  static final FcmService instance = FcmService._();

  StreamSubscription<RemoteMessage>? _messageSubscription;
  StreamSubscription<RemoteMessage>? _openedAppSubscription;

  Future<void> init() async {
    final messaging = FirebaseMessaging.instance;
    if (!await messaging.isSupported()) {
      debugPrint('FCM is not supported on this platform/browser.');
      return;
    }

    await messaging.requestPermission();

    try {
      final token = await messaging.getToken();
      debugPrint('FCM Token: $token');
    } catch (error) {
      debugPrint('Unable to get FCM token: $error');
    }

    _messageSubscription ??= FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      final title = notification?.title;
      final body = notification?.body;
      final content = [title, body]
          .where((part) => part != null && part.isNotEmpty)
          .join('\n');

      messengerKey.currentState?.showSnackBar(
        SnackBar(
          content: Text(content.isEmpty ? 'Notifikasi baru' : content),
        ),
      );
    });

    _openedAppSubscription ??= FirebaseMessaging.onMessageOpenedApp.listen((
      message,
    ) {
      debugPrint('FCM notification opened: ${message.messageId}');
    });
  }
}
