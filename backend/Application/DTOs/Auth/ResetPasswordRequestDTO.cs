using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace Application.DTOs.Auth;

public class ResetPasswordRequestDTO
{
    [JsonPropertyName("email")]
    public string Email { get; set; } = string.Empty;
}


