// Nama: Made Dwi Sulaksana
// NIM: 2415051047

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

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
}
