using System.Text.Json.Serialization;

namespace Application.DTOs.Announcements;

public class CreateAnnouncementDTO
{
	[JsonPropertyName("content")]
	public string Content { get; set; } = string.Empty;
}
