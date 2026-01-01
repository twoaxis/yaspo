abstract class NotificationService {
  Future<void> requestPermission();

  Future<bool> hasPermission();

  Future<String?> getFcmToken();
}
