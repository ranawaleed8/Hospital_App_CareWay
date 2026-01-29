// import 'dart:async';
// import 'dart:developer';
// import 'package:awesome_notifications/awesome_notifications.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:g_project/shared/services/toast_manager.dart';
// import 'package:homei/firebase_options.dart';
// import 'package:homei/shared/services/toast_manager.dart';
//
// const _storage = FlutterSecureStorage();
// const _pendingRouteKey = "pending_notification_route";
// const _pendingIdKey = "pending_notification_Id";
//
// @pragma('vm:entry-point')
// Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
//   await AwesomeNotifications().createNotification(
//     content: NotificationContent(
//       id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
//       channelKey: 'basic_channel',
//       title: message.notification?.title ?? '',
//       body: message.notification?.body ?? '',
//       payload: message.data.map((k, v) => MapEntry(k, v.toString())),
//     ),
//   );
// }
//
// class NotificationUtils {
//   NotificationUtils._();
//   static final NotificationUtils _instance = NotificationUtils._();
//   factory NotificationUtils() => _instance;
//
//   static final AwesomeNotifications awesomeNotifications =
//       AwesomeNotifications();
//   static String? token;
//
// Future<void> configuration() async {
//   await awesomeNotifications.initialize(
//     null,
//     [
//       NotificationChannel(
//         channelKey: 'basic_channel',
//         channelName: 'Basic Notifications',
//         channelDescription: 'Basic notification channel',
//         defaultColor: Colors.blue,
//         importance: NotificationImportance.High,
//       ),
//     ],
//     debug: true,
//   );
//
//
//   await startListeningNotificationEvents();
//   await _initializeFCM();
//   await checkInitialMessage();
// }
//
// Future<void> _initializeFCM() async {
//   await Firebase.initializeApp(
//       options: DefaultFirebaseOptions.currentPlatform);
//
//   token = await FirebaseMessaging.instance.getToken();
//   log('📌 FCM Token: $token');
//
//   FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
//     final payload = message.data.map((k, v) => MapEntry(k, v.toString()));
//     final body = message.notification?.body ?? payload['body'] ?? '';
//
//     final ctx = notificationNavigatorKey.currentContext;
//     if (ctx != null) {
//       ToastManager.showWarning(
//         ctx,
//         "$body",
//         duration: 3500,
//         onTap: () => _handleNotificationClick(payload),
//       );
//     } else {
//       await listenToNotification(message);
//     }
//
//     unreadNotificationsCountListener?.call();
//   });
//
//   FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
//     final payload = message.data.map((k, v) => MapEntry(k, v.toString()));
//     _handleNotificationClick(payload);
//   });
// }
//
//   /// Only store route if app was in terminated mode
//   Future<void> checkInitialMessage() async {
//     RemoteMessage? initialMessage =
//         await FirebaseMessaging.instance.getInitialMessage();
//     if (initialMessage != null) {
//       final payload =
//           initialMessage.data.map((k, v) => MapEntry(k, v.toString()));
//       String ?route = payload['route'];
//       if(route != null && route.isNotEmpty) {
//         if (route.startsWith('/')) {
//           // Remove leading slash for consistency
//           route = route.substring(1);
//             await _storage.write(key: _pendingRouteKey, value: route);
//         await _storage.write(key: _pendingIdKey, value: payload['id'] ?? '');
//         }
//       }
//
//     }
//   }
//
//   /// Call this from HomeScreen initState after first build
//   static Future<void> checkAndNavigateFromStorage() async {
//     String? route = await _storage.read(key: _pendingRouteKey);
//     String? id = await _storage.read(key: _pendingIdKey);
//     if (route != null && notificationNavigatorKey.currentState != null) {
//       if (route.startsWith('/')) {
//         route = route.substring(1);
//       }
//       notificationNavigatorKey.currentState!.pushNamed(route,arguments: id != null ? int.tryParse(id) : null,);
//       await _storage.delete(key: _pendingRouteKey);
//     }
//   }
//
//   static Future<void> listenToNotification(RemoteMessage message) async {
//     await awesomeNotifications.createNotification(
//       content: NotificationContent(
//         id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
//         channelKey: 'basic_channel',
//         title: message.notification?.title ?? '',
//         body: message.notification?.body ?? '',
//         payload: message.data.map((k, v) => MapEntry(k, v.toString())),
//       ),
//     );
//   }
//
//   Future<void> checkingPermissionNotification() async {
//     if (!await awesomeNotifications.isNotificationAllowed()) {
//       await awesomeNotifications.requestPermissionToSendNotifications();
//     }
//   }
//
//   Future<void> startListeningNotificationEvents() async {
//     awesomeNotifications.setListeners(
//       onActionReceivedMethod: onActionReceivedMethod,
//     );
//   }
//
//   @pragma("vm:entry-point")
//   static Future<void> onActionReceivedMethod(ReceivedAction action) async {
//     String? route = action.payload?['route'];
//     if (route != null) {
//       // Foreground or background click
//       if (notificationNavigatorKey.currentState != null) {
//         if (route.startsWith('/')) {
//           route = route.substring(1); // remove the leading '/'
//         }
//         notificationNavigatorKey.currentState!.pushNamed(route);
//       } else {
//         await _storage.write(key: _pendingRouteKey, value: route);
//       }
//     }
//   }
//
//   static void _handleNotificationClick(Map<String, String> payload) {
//     log('📌 Notification clicked: $payload');
//     final id = payload['id'];
//     String? route = payload['route'];
//     if (route != null) {
//       if (route.startsWith('/')) {
//         route = route.substring(1); // remove the leading '/'
//       }
//       notificationNavigatorKey.currentState!.pushNamed(
//         route,
//         arguments: id != null ? int.tryParse(id) : null,
//       );
//     }
//   }
// }
//
// final GlobalKey<NavigatorState> notificationNavigatorKey =
//     GlobalKey<NavigatorState>();
//
// void Function()? unreadNotificationsCountListener;
