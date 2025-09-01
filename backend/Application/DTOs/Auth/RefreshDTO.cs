using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace Application.DTOs.Auth;

public class RefreshDTO
{
	[Required]
	[JsonPropertyName("refresh_token")]
	public string RefreshToken { get; set; } = string.Empty;
}
