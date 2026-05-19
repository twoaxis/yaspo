using System;

namespace Domain.Entities;

public class MeetingChatMessage
{
	public int Id { get; set; }
	public int MeetingId { get; set; }
	public Meeting Meeting { get; set; } = null!;
	public string SenderId { get; set; } = string.Empty;
	public string SenderName { get; set; } = string.Empty;
	public string Message { get; set; } = string.Empty;
	public DateTime SentAt { get; set; } = DateTime.UtcNow;

	public MeetingChatMessage() {}

	public MeetingChatMessage(int meetingId, string senderId, string senderName, string message)
	{
		MeetingId = meetingId;
		SenderId = senderId;
		SenderName = senderName;
		Message = message;
	}
}
