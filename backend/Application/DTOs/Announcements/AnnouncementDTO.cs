
using System.Text.Json.Serialization;

namespace Application.DTOs.Announcements;

public class AnnouncementDTO
{
	[JsonPropertyName("id")]
	public string Id { get; set; } = string.Empty;

	[JsonPropertyName("content")]
	public string Content { get; set; } = string.Empty;

	[JsonPropertyName("author")]
	public string AuthorName { get; set; } = string.Empty;

	[JsonPropertyName("created_at")]
	public DateTime CreatedAt { get; set; } = DateTime.UtcNow.ToUniversalTime();
}
