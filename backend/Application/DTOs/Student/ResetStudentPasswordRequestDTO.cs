using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace Application.DTOs.Student;

public class ResetStudentPasswordRequestDTO
{
	[JsonPropertyName("autogenerate_password")]
	public bool AutogeneratePassword { get; set; } = false;
	[JsonPropertyName("password")]
	public string Password { get; set; } = string.Empty;
	[JsonPropertyName("send_instructions")]
	public bool SendInstructions { get; set; } = true;

}
