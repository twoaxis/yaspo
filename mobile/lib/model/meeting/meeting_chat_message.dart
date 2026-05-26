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
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      meetingId: json['meetingId'] is int ? json['meetingId'] as int : int.tryParse(json['meetingId']?.toString() ?? '') ?? 0,
      senderId: json['senderId']?.toString() ?? '',
      senderName: json['senderName']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      sentAt: json['sentAt']?.toString() ?? '',
    );
  }
}
