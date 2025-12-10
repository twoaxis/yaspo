
using System.Text.Json.Serialization;

namespace Application.DTOs.GradeSheets;

public class GradeRecordDTO
{
	[JsonPropertyName("id")]
	public string Id { get; set; } = string.Empty;

	[JsonPropertyName("student_id")]
	public string StudentId { get; set; } = string.Empty;

	[JsonPropertyName("grade")]
	public string Grade { get; set; } = string.Empty;
}
