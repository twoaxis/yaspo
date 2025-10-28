using System.Text.Json.Serialization;

namespace Application.DTOs.GradeSheets;

public class CreateGradeSheetDTO
{
	[JsonPropertyName("name")]
	public string Name { get; set; } = string.Empty;

	[JsonPropertyName("visible")]
	public bool IsVisible { get; set; }
}
