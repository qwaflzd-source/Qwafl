import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
}

/// Initializes Firebase Cloud Messaging safely. If google-services.json is
/// missing, initialization fails silently and the app keeps working.
class PushNotificationService {
  static bool _initialized = false;

  static bool get isReady => _initialized;

  static Future<void> init() async {
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      final messaging = FirebaseMessaging.instance;
      // Requests POST_NOTIFICATIONS on Android 13+ and alert permission on iOS.
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      // Handle foreground messages — log them so they appear in the console.
      // On Android, the system-tray notification is handled by the FCM SDK
      // automatically (the notification channel is created in MainActivity.kt).
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('FCM foreground message: ${message.notification?.title}');
      });

      // Handle notification tap when app is in background or terminated.
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('FCM notification tapped: ${message.notification?.title}');
      });

      _initialized = true;
    } catch (e) {
      debugPrint('Firebase init skipped: $e');
    }
  }

  static Future<String?> getToken() async {
    if (!_initialized) return null;
    try {
      // ignore: deprecated_member_use
      return await FirebaseMessaging.instance.getToken();
    } catch (e) {
      debugPrint('FCM token error: $e');
      return null;
    }
  }
}
