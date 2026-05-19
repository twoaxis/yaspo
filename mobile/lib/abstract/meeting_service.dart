import 'package:yaspo_mobile/model/meeting/meeting.dart';
import 'package:yaspo_mobile/model/meeting/meeting_chat_message.dart';

abstract class MeetingService {
  Future<List<Meeting>> getMeetings([String classId = 'single']);

  /// Returns {meeting, token}
  Future<Map<String, dynamic>> startMeeting(
    String name, [
    String classId = 'single',
  ]);

  /// Returns the LiveKit token
  Future<String> joinMeeting(int meetingId, [String classId = 'single']);

  Future<void> endMeeting(int meetingId, [String classId = 'single']);

  Future<void> leaveMeeting(int meetingId, [String classId = 'single']);

  Future<List<MeetingChatMessage>> getChatMessages(
    int meetingId, [
    String classId = 'single',
  ]);

  Future<MeetingChatMessage> sendChatMessage(
    int meetingId,
    String message, [
    String classId = 'single',
  ]);
}
