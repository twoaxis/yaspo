using System.Text.Json.Serialization;

namespace Application.DTOs.GradeSheets;

public class SetGradeSheetVisibilityDTO
{
	[JsonPropertyName("visible")]
	public bool IsVisible { get; set; }
}
