using System;

namespace Application.DTOs.Meetings;

public class MeetingChatMessageDTO
{
	public int Id { get; set; }
	public int MeetingId { get; set; }
	public string SenderId { get; set; } = string.Empty;
	public string SenderName { get; set; } = string.Empty;
	public string Message { get; set; } = string.Empty;
	public DateTime SentAt { get; set; }
}
