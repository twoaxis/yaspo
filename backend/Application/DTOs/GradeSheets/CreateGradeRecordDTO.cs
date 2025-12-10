
using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace Application.DTOs.GradeSheets;

public class CreateGradeRecordDTO
{
	[Required]
	[JsonPropertyName("student_id")]
	public string StudentId { get; set; } = string.Empty;

	[Required]
	[JsonPropertyName("grade")]
	public string Grade { get; set; } = string.Empty;
}
