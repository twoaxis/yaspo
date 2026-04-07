import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';

class RemoteAnalyticsService extends AnalyticsService {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  @override
  Future<void> identifyUser(String uid, String type) async {
    await _analytics.setUserId(id: uid);
    await _analytics.setUserProperty(name: 'type', value: type);
  }

  @override
  Future<void> clearUser() async {
    await _analytics.setUserId(id: null);
    await _analytics.setUserProperty(name: 'type', value: null);
  }

  @override
  Future<void> trackEvent(
    String eventName, {
    Map<String, Object>? parameters,
  }) async {
    await _analytics.logEvent(name: eventName, parameters: parameters);
  }
}
