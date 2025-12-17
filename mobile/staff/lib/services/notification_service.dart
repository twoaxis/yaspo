// import 'dart:developer';
//
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
//
// class NotificationService {
//   static final NotificationService _instance = NotificationService._internal();
//   factory NotificationService() => _instance;
//   NotificationService._internal();
//
//   final FlutterLocalNotificationsPlugin _notificationsPlugin =
//   FlutterLocalNotificationsPlugin();
//
//   bool _firebaseConfigured = false;
//   bool _permissionsAndLocalInitialized = false;
//
//   Future<void> configureFirebaseOnly() async {
//     if (_firebaseConfigured) return;
//
//     FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
//
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       if (message.notification != null) {
//         showNotification(
//           id: 0,
//           title: message.notification?.title,
//           body: message.notification?.body,
//           payload: message.data['screen'],
//         );
//       }
//     });
//
//     _firebaseConfigured = true;
//   }
//
//   Future<void> requestPermissionAndInitializeLocal() async {
//     if (_permissionsAndLocalInitialized) return;
//
//     await FirebaseMessaging.instance.requestPermission(
//       alert: true,
//       badge: true,
//       sound: true,
//     );
//
//     const AndroidInitializationSettings android = AndroidInitializationSettings('@mipmap/ic_launcher');
//
//     const DarwinInitializationSettings ios = DarwinInitializationSettings(
//       requestAlertPermission: false,
//       requestBadgePermission: false,
//       requestSoundPermission: false,
//     );
//
//     await _notificationsPlugin.initialize(
//       const InitializationSettings(android: android, iOS: ios),
//       onDidReceiveNotificationResponse: (response) {
//         if (response.payload != null) {
//           log("Notification tapped with payload: ${response.payload}");
//         }
//       },
//     );
//
//     const AndroidNotificationChannel channel = AndroidNotificationChannel(
//       'high_importance_channel',
//       'High Importance Notifications',
//       description: 'This channel is used for important notifications.',
//       importance: Importance.high,
//       playSound: true,
//     );
//
//     final androidPlugin = _notificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
//     await androidPlugin?.createNotificationChannel(channel);
//
//     final token = await FirebaseMessaging.instance.getToken();
//     log("FCM Token: $token");
//
//     _permissionsAndLocalInitialized = true;
//   }
//
//   static Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//     await NotificationService().showNotification(
//       id: 0,
//       title: message.notification?.title ?? "Background Message",
//       body: message.notification?.body ?? "You have a new message",
//     );
//   }
//
//   Future<void> showNotification({
//     required int id,
//     String? title,
//     String? body,
//     String? payload,
//   }) async {
//     await _notificationsPlugin.show(
//       id,
//       title,
//       body,
//       const NotificationDetails(
//         android: AndroidNotificationDetails(
//           'high_importance_channel',
//           'High Importance Notifications',
//           channelDescription: 'Important notifications channel',
//           importance: Importance.high,
//           priority: Priority.high,
//           icon: '@mipmap/ic_launcher',
//         ),
//         iOS: DarwinNotificationDetails(),
//       ),
//       payload: payload,
//     );
//   }
// }