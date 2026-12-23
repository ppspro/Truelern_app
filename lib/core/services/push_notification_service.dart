import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../network/api_client.dart';
import 'local_notification_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
}

class PushNotificationService {
  const PushNotificationService._();

  static StreamSubscription<String>? _onTokenRefreshSub;
  static String? _registeredToken;
  static bool _initialized = false;

  static Future<void> initializeAndRegister(
    ApiClient apiClient, {
    void Function(String payload)? onNotificationTap,
  }) async {
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);

      if (!_initialized) {
        _initialized = true;
        FirebaseMessaging.onMessage.listen((message) {
          final notification = message.notification;
          if (notification == null) return;
          LocalNotificationService.instance.showNow(
            id: message.messageId?.hashCode.abs() ?? DateTime.now().millisecond,
            title: notification.title ?? 'TrueLern update',
            body: notification.body ?? 'You have a new update from TrueLern.',
            payload: _payloadFromMessage(message),
          );
        });

        FirebaseMessaging.onMessageOpenedApp.listen((message) {
          final payload = _payloadFromMessage(message);
          if (payload != null && payload.isNotEmpty) {
            onNotificationTap?.call(payload);
          }
        });

        final initialMessage = await messaging.getInitialMessage();
        final initialPayload = initialMessage != null
            ? _payloadFromMessage(initialMessage)
            : null;
        if (initialPayload != null && initialPayload.isNotEmpty) {
          onNotificationTap?.call(initialPayload);
        }
      }

      final token = await messaging.getToken();
      if (token != null && token.trim().isNotEmpty) {
        await _register(apiClient, token.trim());
      }

      await _onTokenRefreshSub?.cancel();
      _onTokenRefreshSub = messaging.onTokenRefresh.listen((nextToken) {
        final trimmed = nextToken.trim();
        if (trimmed.isNotEmpty) {
          _register(apiClient, trimmed);
        }
      });
    } catch (error) {
      // Firebase platform configuration may be absent in local dev builds.
      if (kDebugMode) debugPrint('Push registration unavailable: $error');
    }
  }

  static Future<void> unregister(ApiClient apiClient) async {
    final token = _registeredToken;
    if (token == null || token.isEmpty) return;
    try {
      await apiClient.delete<dynamic>(
        '/notifications/devices',
        queryParameters: {'token': token},
      );
      _registeredToken = null;
    } catch (error) {
      if (kDebugMode) debugPrint('Push token removal failed: $error');
    }
  }

  static String? _payloadFromMessage(RemoteMessage message) {
    final route = message.data['route']?.toString().trim();
    if (route != null && route.isNotEmpty) return route;
    final type = message.data['type']?.toString().trim().toLowerCase();
    final id = message.data['id']?.toString().trim();
    if (type == 'demo' && id != null && id.isNotEmpty) return 'demo:$id';
    if (type == 'assignment') return '/parent/assignments';
    if (type == 'certificate') return '/parent/certificates';
    if (type == 'invoice' || type == 'payment') return '/parent/invoices';
    if (type == 'attendance' || type == 'class') return '/parent/classes';
    return '/parent/notifications';
  }

  static Future<void> _register(ApiClient apiClient, String token) async {
    final info = await PackageInfo.fromPlatform();
    await apiClient.post<Map<String, dynamic>>(
      '/notifications/devices',
      data: {
        'token': token,
        'platform': Platform.isIOS ? 'ios' : 'android',
        'appVersion': info.version,
      },
    );
    _registeredToken = token;
  }
}
