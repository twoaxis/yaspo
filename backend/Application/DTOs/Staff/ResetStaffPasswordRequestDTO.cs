using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace Application.DTOs.Staff;

public class ResetStaffPasswordRequestDTO
{
    [Required]
    [JsonPropertyName("autogenerate_password")]
    public bool AutogeneratePassword { get; set; }
    [JsonPropertyName("password")]
    public string? Password { get; set; }
    [Required]
    [JsonPropertyName("send_instructions")]
    public bool SendInstructions { get; set; }
}
