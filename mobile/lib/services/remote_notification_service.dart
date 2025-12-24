import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:yaspo_staff/abstract/notification_service.dart';

class RemoteNotificationService extends NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  @override
  Future<void> requestPermission() async {
    await _messaging.requestPermission();
  }

  @override
  Future<bool> hasPermission() async {
    final settings = await _messaging.getNotificationSettings();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  @override
  Future<String?> getFcmToken() async {
    return await _messaging.getToken();
  }
}
