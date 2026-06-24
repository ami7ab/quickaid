import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PushNotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static Future<void> initialize() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    final token = await _messaging.getToken();

    debugPrint('FCM TOKEN: $token');

    if (token != null) {
      await saveToken(token);
    }

    FirebaseMessaging.instance.onTokenRefresh.listen(saveToken);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint(
        'Foreground notification: ${message.notification?.title}',
      );
    });
  }

  static Future<void> saveToken(String token) async {
    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) return;

    try {
      await Supabase.instance.client
          .from('user_devices')
          .delete()
          .eq('user_id', user.id);

      await Supabase.instance.client.from('user_devices').insert({
        'user_id': user.id,
        'fcm_token': token,
        'platform': kIsWeb
            ? 'web'
            : Platform.isAndroid
            ? 'android'
            : 'flutter',
      });

      debugPrint('FCM token saved successfully');
    } catch (error) {
      debugPrint('FCM token save failed: $error');
    }
  }
}