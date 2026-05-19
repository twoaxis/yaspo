using System.ComponentModel.DataAnnotations;

namespace Application.DTOs.Meetings;

public class SendChatMessageDTO
{
	[Required]
	public string Message { get; set; } = string.Empty;
}
