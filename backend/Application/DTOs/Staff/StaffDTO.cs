using System.Text.Json.Serialization;

namespace Application.DTOs.Student;

public class StaffDTO
{
	[JsonPropertyName("id")]
	public string Id { get; set; } = string.Empty;
	[JsonPropertyName("name")]
	public string Name { get; set; } = string.Empty;
	[JsonPropertyName("email")]
    public string Email { get; set; }= string.Empty;
	[JsonPropertyName("permissions")]
	public List<string> Permissions { get; set; } = [];
}
