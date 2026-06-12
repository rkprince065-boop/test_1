import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// This must be a top-level function (outside of any class)
// to handle messages when the app is completely closed or in the background.
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint("Handling a background message: ${message.messageId}");
}

class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> initialize() async {
    // 1. Request Permission (Shows the "Allow Notifications" popup on iOS and Android 13+)
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('User granted notification permissions.');
    } else {
      debugPrint('User declined notification permissions.');
      return; // Stop here if they said no
    }

    // 2. Get the unique FCM Token for this specific device
    String? token = await _messaging.getToken();
    if (token != null) {
      await saveTokenToDatabase(token);
    }

    // 3. Listen for token refreshes (in case the device changes its token)
    _messaging.onTokenRefresh.listen(saveTokenToDatabase);

    // 4. Handle messages when the app is OPEN and in the FOREGROUND
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Got a message whilst in the foreground!');
      debugPrint('Message data: ${message.data}');

      if (message.notification != null) {
        debugPrint(
          'Message also contained a notification: ${message.notification?.title}',
        );
        // Note: To show a visual banner while the app is open, we usually use
        // the 'flutter_local_notifications' package. For today, we will just log it!
      }
    });

    // 5. Handle background messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  // Helper to save the token to Firestore so we know WHERE to send messages
  Future<void> saveTokenToDatabase(String token) async {
    String? userId = FirebaseAuth.instance.currentUser?.uid;

    if (userId != null) {
      await FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .set({
        'fcmToken': token,
      }, 
      SetOptions(merge: true));
      debugPrint("FCM Token saved securely to user profile.");
    }
  }
}
