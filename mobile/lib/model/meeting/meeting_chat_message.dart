class MeetingChatMessage {
  final int id;
  final int meetingId;
  final String senderId;
  final String senderName;
  final String message;
  final String sentAt;

  const MeetingChatMessage({
    required this.id,
    required this.meetingId,
    required this.senderId,
    required this.senderName,
    required this.message,
    required this.sentAt,
  });

  factory MeetingChatMessage.fromJson(Map<String, dynamic> json) {
    return MeetingChatMessage(
      id: json['id'] as int,
      meetingId: json['meetingId'] as int,
      senderId: json['senderId'] as String,
      senderName: json['senderName'] as String,
      message: json['message'] as String,
      sentAt: json['sentAt'] as String,
    );
  }
}
