import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Firebase notifications for when the app is in the background or closed: the
/// system shows them itself. While the app is open the socket does that work,
/// so nothing listens for messages here.
///
/// Without the Firebase config file (android/app/google-services.json) this
/// stays off and the app works as before.
class PushNotifications {
  bool _ready = false;

  Future<void> init() async {
    try {
      await Firebase.initializeApp();
      _ready = true;
    } catch (e) {
      debugPrint('[KEETO] Firebase is not set up: $e');
    }
  }

  /// This device's token, sent with the login. Asks to allow notifications
  /// first. Never holds the login back: null when it cannot be had.
  Future<String?> token() async {
    if (!_ready) return null;
    try {
      await FirebaseMessaging.instance.requestPermission();
      final token = await FirebaseMessaging.instance.getToken().timeout(const Duration(seconds: 5));
      // To send a test notification from the Firebase Console.
      if (kDebugMode) debugPrint('[KEETO] FCM token: $token');
      return token;
    } catch (e) {
      debugPrint('[KEETO] No FCM token: $e');
      return null;
    }
  }
}
