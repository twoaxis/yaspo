using System.Text.Json.Serialization;

namespace Application.DTOs.GradeSheets;

public class GradeSheetDTO
{
	[JsonPropertyName("id")]
	public string Id { get; set; } = string.Empty;

	[JsonPropertyName("name")]
	public string Name { get; set; } = string.Empty;

	[JsonPropertyName("visible")]
	[JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
	public bool? IsVisible { get; set; } = null;

	[JsonPropertyName("grade")]
	[JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
	public string? Grade { get; set; } = null;
}
