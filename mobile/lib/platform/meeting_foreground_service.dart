import 'package:flutter/services.dart';

const _channel = MethodChannel('org.twoaxis.yaspo/meeting_service');
const _eventChannel = EventChannel('org.twoaxis.yaspo/meeting_events');

class MeetingForegroundServiceBridge {
  static Stream<String>? _eventStream;

  /// Start the foreground service notification.
  static Future<void> start({
    required String meetingName,
    required bool micOn,
  }) async {
    try {
      await _channel.invokeMethod('startService', {
        'meetingName': meetingName,
        'micOn': micOn,
      });
    } catch (_) {}
  }

  /// Stop the foreground service notification.
  static Future<void> stop() async {
    try {
      await _channel.invokeMethod('stopService');
    } catch (_) {}
  }

  /// Update the notification to reflect new mic state.
  static Future<void> updateMicState(bool micOn) async {
    try {
      await _channel.invokeMethod('updateMicState', {'micOn': micOn});
    } catch (_) {}
  }

  /// Listen for events from the notification buttons (hangup / mute).
  static Stream<String> get events {
    _eventStream ??= _eventChannel
        .receiveBroadcastStream()
        .map((event) => event as String);
    return _eventStream!;
  }
}
