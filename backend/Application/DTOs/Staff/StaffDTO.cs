using System.Text.Json.Serialization;

namespace Application.DTOs.Staff;

public class StaffDTO
{
	[JsonPropertyName("id")]
	public string Id { get; set; } = string.Empty;
	[JsonPropertyName("name")]
	public string Name { get; set; } = string.Empty;
	[JsonPropertyName("email")]
    public string Email { get; set; }= string.Empty;
	[JsonPropertyName("created_at")]
	public DateTime CreatedAt { get; set; } = DateTime.UtcNow.ToUniversalTime();
	[JsonPropertyName("permissions")]
	public List<string> Permissions { get; set; } = [];
}
