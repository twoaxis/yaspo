using System.Text.Json.Serialization;

namespace Application.DTOs.Student;

public class GradeSheetDTO
{
	[JsonPropertyName("id")]
	public string Id { get; set; } = string.Empty;

	[JsonPropertyName("name")]
	public string Name { get; set; } = string.Empty;

	[JsonPropertyName("visible")]
	public bool IsVisible { get; set; }
}
