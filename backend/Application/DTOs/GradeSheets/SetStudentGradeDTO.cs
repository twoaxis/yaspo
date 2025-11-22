using System.Text.Json.Serialization;

namespace Application.DTOs.GradeSheets;

public class SetStudentGradeDTO
{
	[JsonPropertyName("grade")]
	public string Grade { get; set; } = string.Empty;
}
