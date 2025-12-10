using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace Application.DTOs.GradeSheets;

public class CreateGradeSheetDTO
{
	[Required]
	[JsonPropertyName("name")]
	public string Name { get; set; } = string.Empty;

	[Required]
	[JsonPropertyName("visible")]
	public bool IsVisible { get; set; }
}
