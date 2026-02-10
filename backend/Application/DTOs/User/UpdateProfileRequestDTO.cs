using Domain.Enums;
using System.Text.Json.Serialization;

namespace Application.DTOs.User;

public class UpdateProfileRequestDTO
{
    [JsonPropertyName("name")]
    public string Name { get; set; } = string.Empty;

	[JsonPropertyName("type")]
	public string Type { get; set; } = string.Empty;
	[JsonPropertyName("email")]
	public string Email { get; set; } = string.Empty;
}
