using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace Application.DTOs.Student;

public class AddStudentRequestDTO
{
	[JsonPropertyName("name")]
    [Required]
    public string Name { get; set; } = string.Empty;
    
	[JsonPropertyName("email")]
	[Required]
    [EmailAddress]
    public string Email { get; set; } = string.Empty;
	[JsonPropertyName("autogenerate_password")]
    public bool AutogeneratePassword { get; set; } = false;
	[JsonPropertyName("password")]
    public string Password { get; set; } = string.Empty;
	[JsonPropertyName("send_instructions")]
    public bool SendInstructions { get; set; } = true;

}
