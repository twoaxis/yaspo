using System.Text.Json.Serialization;

namespace Application.DTOs.GradeSheets;

public class StudentGradeDTO
{
	[JsonPropertyName("grade_sheet_id")]
	public string GradeSheetId { get; set; } = string.Empty;

	[JsonPropertyName("grade_sheet_name")]
	public string GradeSheetName { get; set; } = string.Empty;

	[JsonPropertyName("grade")]
	public string Grade { get; set; } = string.Empty;
}
