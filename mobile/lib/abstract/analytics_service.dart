abstract class AnalyticsService {
  Future<void> identifyUser(String uid, String type);

  Future<void> clearUser();

  Future<void> trackEvent(String eventName, {Map<String, Object>? parameters});
}
