
using System.Text.Json.Serialization;

namespace Application.DTOs.Student;

public class CreateGradeRecordDTO
{
	[JsonPropertyName("student_id")]
	public string StudentId { get; set; } = string.Empty;

	[JsonPropertyName("grade")]
	public string Grade { get; set; } = string.Empty;
}
