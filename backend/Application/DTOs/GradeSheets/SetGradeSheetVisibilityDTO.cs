using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace Application.DTOs.GradeSheets;

public class SetGradeSheetVisibilityDTO
{
	[Required]
	[JsonPropertyName("visible")]
	public bool IsVisible { get; set; }
}
