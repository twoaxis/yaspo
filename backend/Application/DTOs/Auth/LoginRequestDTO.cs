using System.Text.Json.Serialization;

namespace Application.DTOs.Auth;
using System.ComponentModel.DataAnnotations;
using System.Reflection.Metadata;

public class LoginRequestDTO
{

	[Required]
	[EmailAddress]
	[JsonPropertyName("email")]
	public string Email { get; set; } = string.Empty;

	[JsonPropertyName("password")]
	[MinLength(6)]
	public string Password { get; set; } = string.Empty;

	[JsonPropertyName("fcm_token")]
	public string FcmToken { get; set; } = string.Empty;
	 
}
