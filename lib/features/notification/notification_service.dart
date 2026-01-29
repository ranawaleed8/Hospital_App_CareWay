import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  // Local Notifications Plugin
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  // Stream for real-time notification events
  static final StreamController<RemoteMessage> _onNotificationController =
      StreamController<RemoteMessage>.broadcast();
  static Stream<RemoteMessage> get onNotificationReceived =>
      _onNotificationController.stream;

  // Initialization
  static Future<void> initialize() async {
    // 1) Android Channel Creation (VERY IMPORTANT)
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'Used for important notifications.',
      importance: Importance.high,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    // 2) Android Settings
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // 3) iOS settings
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    // Initialize plugin
    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final String? payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          print("Notification clicked → payload: $payload");
        }
      },
    );
  }

  // Show notification safely
  static Future<void> showNotification(RemoteMessage message) async {
    final notification = message.notification;

    // Safety checks
    if (notification == null) return;

    final androidDetails = AndroidNotificationDetails(
      'high_importance_channel',
      'High Importance Notifications',
      channelDescription: 'Used for important notifications.',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iOSDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iOSDetails,
    );

    // Safe unique ID
    final int id = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    await _localNotifications.show(
      id,
      notification.title ?? 'إشعار جديد',
      notification.body ?? '',
      details,
      payload: message.data.isNotEmpty ? message.data.toString() : '',
    );

    // Stream event safely
    if (!_onNotificationController.isClosed) {
      _onNotificationController.add(message);
    }
  }

  static void dispose() {
    _onNotificationController.close();
  }
}
