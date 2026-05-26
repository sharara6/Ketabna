import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ketabna/core/router/notification_navigation.dart';
import 'package:ketabna/features/notifications/domain/models/notification_model.dart';
import 'package:ketabna/features/notifications/presentation/providers/notifications_provider.dart';

/// Top-level handler required by firebase_messaging for background/terminated state.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Firebase is already initialized by the time this runs.
  debugPrint('NotificationService [background]: ${message.messageId}');
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(ref);
});

/// Handles FCM token lifecycle, permission requests, and foreground message display.
///
/// Initialization flow:
///   1. main() calls FirebaseMessaging.onBackgroundMessage (top-level fn above).
///   2. After user signs in, call [initialize(userId)] once.
///   3. [initialize] requests permission, fetches token, stores it in Firestore,
///      and wires up foreground + tap handlers.
class NotificationService {
  NotificationService(this._ref);

  final Ref _ref;
  final _messaging = FirebaseMessaging.instance;
  final _localNotifications = FlutterLocalNotificationsPlugin();

  static const _androidChannelId = 'ketabna_general';
  static const _androidChannelName = 'Ketabna Notifications';

  bool _initialized = false;

  Future<void> initialize(String userId) async {
    if (_initialized) return;
    _initialized = true;

    await _requestPermission();
    await _setupLocalNotifications();
    await _saveToken(userId);
    _listenTokenRefresh(userId);
    _listenForegroundMessages();
    _listenNotificationTaps();
  }

  // ─── Permission ─────────────────────────────────────────────────────────────

  Future<void> _requestPermission() async {
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );
      debugPrint(
          'NotificationService: permission ${settings.authorizationStatus}');
    } catch (e) {
      debugPrint('NotificationService._requestPermission: $e');
    }
  }

  // ─── Local notifications (foreground display) ────────────────────────────────

  Future<void> _setupLocalNotifications() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _localNotifications.initialize(
      const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: _onLocalNotificationTap,
    );

    if (Platform.isAndroid) {
      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              _androidChannelId,
              _androidChannelName,
              importance: Importance.high,
              showBadge: true,
            ),
          );
    }

    // iOS: show notifications in foreground
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  void _onLocalNotificationTap(NotificationResponse response) {
    _handlePayload(response.payload);
  }

  Future<void> _showLocalNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      _androidChannelId,
      _androidChannelName,
      channelDescription: 'Book swap, chat and club notifications',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    await _localNotifications.show(
      id,
      title,
      body,
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
      payload: payload,
    );
  }

  // ─── Token management ────────────────────────────────────────────────────────

  Future<void> _saveToken(String userId) async {
    try {
      final token = await _messaging.getToken();
      if (token != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .update({'fcmToken': token});
        debugPrint('NotificationService: token saved');
      }
    } catch (e) {
      debugPrint('NotificationService._saveToken: $e');
    }
  }

  void _listenTokenRefresh(String userId) {
    _messaging.onTokenRefresh.listen((token) async {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .update({'fcmToken': token});
      } catch (e) {
        debugPrint('NotificationService._listenTokenRefresh: $e');
      }
    });
  }

  // ─── Message handlers ────────────────────────────────────────────────────────

  void _listenForegroundMessages() {
    FirebaseMessaging.onMessage.listen((message) async {
      debugPrint('NotificationService [foreground]: ${message.messageId}');

      final notification = message.notification;
      final data = message.data;

      // Show in-app toast via Riverpod
      final type = AppNotificationTypeX.fromValue(data['type'] ?? '');
      final toast = AppNotification(
        id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        userId: '',
        type: type,
        title: notification?.title ?? '',
        body: notification?.body ?? '',
        data: data,
        isRead: false,
        createdAt: DateTime.now(),
        senderName: data['senderName'],
      );
      _ref.read(notificationToastProvider.notifier).show(toast);

      // Also show a local system notification on Android
      if (Platform.isAndroid && notification != null) {
        await _showLocalNotification(
          id: message.hashCode,
          title: notification.title ?? '',
          body: notification.body ?? '',
          payload: _encodePayload(data),
        );
      }
    });
  }

  void _listenNotificationTaps() {
    // App opened from a notification (background → foreground)
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _handlePayload(_encodePayload(message.data));
    });

    // App launched from a terminated state via notification
    _messaging.getInitialMessage().then((message) {
      if (message != null) {
        _handlePayload(_encodePayload(message.data));
      }
    });
  }

  // ─── Deep-link routing ───────────────────────────────────────────────────────

  String _encodePayload(Map<String, dynamic> data) {
    final entries = data.entries.map((e) => '${e.key}=${e.value}').join('&');
    return entries;
  }

  void _handlePayload(String? payload) {
    if (payload == null || payload.isEmpty) return;
    final map = Map.fromEntries(
      payload.split('&').map((e) {
        final parts = e.split('=');
        return MapEntry(parts.first, parts.length > 1 ? parts.last : '');
      }),
    );
    _routeToNotification(map);
  }

  /// Routes the user based on notification data. Uses the navigator key registered
  /// in [NotificationNavigatorObserver] or go_router's router delegate.
  void _routeToNotification(Map<String, dynamic> data) {
    final normalized = normalizeNotificationData(data);
    final type =
        AppNotificationTypeX.fromValue(normalized['type'] as String? ?? '');
    debugPrint(
        'NotificationService._routeToNotification: type=$type data=$normalized');
    _ref
        .read(pendingNotificationRouteProvider.notifier)
        .setPending(type, normalized);
  }

  Future<void> clearFcmToken(String userId) async {
    try {
      await _messaging.deleteToken();
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .update({'fcmToken': FieldValue.delete()});
    } catch (e) {
      debugPrint('NotificationService.clearFcmToken: $e');
    }
  }
}
