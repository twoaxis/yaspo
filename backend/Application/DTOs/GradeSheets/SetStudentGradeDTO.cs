using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace Application.DTOs.GradeSheets;

public class SetStudentGradeDTO
{
	[Required]
	[JsonPropertyName("grade")]
	public string Grade { get; set; } = string.Empty;
}
