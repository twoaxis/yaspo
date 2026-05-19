import 'package:yaspo_mobile/abstract/meeting_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/model/meeting/meeting.dart';
import 'package:yaspo_mobile/model/meeting/meeting_chat_message.dart';

class RemoteMeetingService extends MeetingService {
  @override
  Future<List<Meeting>> getMeetings([String classId = 'single']) async {
    final response = await authenticatedDio.get('/classes/$classId/meetings');
    if (response.statusCode == 200) {
      final List<dynamic> data = response.data;
      return data.map((e) => Meeting.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<Map<String, dynamic>> startMeeting(
    String name, [
    String classId = 'single',
  ]) async {
    final response = await authenticatedDio.post(
      '/classes/$classId/meetings',
      data: {'name': name},
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = response.data as Map<String, dynamic>;
      return {
        'meeting': Meeting.fromJson(data['meeting'] as Map<String, dynamic>),
        'token': data['token'] as String,
      };
    }
    throw Exception('Failed to start meeting');
  }

  @override
  Future<String> joinMeeting(int meetingId, [String classId = 'single']) async {
    final response = await authenticatedDio.post(
      '/classes/$classId/meetings/$meetingId/join',
    );
    if (response.statusCode == 200) {
      return response.data['token'] as String;
    }
    throw Exception('Meeting is no longer active');
  }

  @override
  Future<void> endMeeting(int meetingId, [String classId = 'single']) async {
    await authenticatedDio.post('/classes/$classId/meetings/$meetingId/end');
  }

  @override
  Future<void> leaveMeeting(int meetingId, [String classId = 'single']) async {
    await authenticatedDio.post('/classes/$classId/meetings/$meetingId/leave');
  }

  @override
  Future<List<MeetingChatMessage>> getChatMessages(
    int meetingId, [
    String classId = 'single',
  ]) async {
    final response = await authenticatedDio.get(
      '/classes/$classId/meetings/$meetingId/chat',
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = response.data;
      return data.map((e) => MeetingChatMessage.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<MeetingChatMessage> sendChatMessage(
    int meetingId,
    String message, [
    String classId = 'single',
  ]) async {
    final response = await authenticatedDio.post(
      '/classes/$classId/meetings/$meetingId/chat',
      data: {'message': message},
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return MeetingChatMessage.fromJson(
        response.data as Map<String, dynamic>,
      );
    }
    throw Exception('Failed to send chat message');
  }
}
