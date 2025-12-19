using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace Application.DTOs.Auth;

public class LogoutDTO
{
	[Required]
	[JsonPropertyName("refresh_token")]
	public string RefreshToken { get; set; } = string.Empty;

	[JsonPropertyName("fcm_token")]
	public string? FcmToken { get; set; }
}
