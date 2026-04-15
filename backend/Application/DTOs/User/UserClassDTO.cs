using System.Text.Json.Serialization;

namespace Application.DTOs.User;

public class UserClassDTO
{
	[JsonPropertyName("id")]
	public string Id { get; set; } = string.Empty;

	[JsonPropertyName("name")]
	public string Name { get; set; } = string.Empty;
}
