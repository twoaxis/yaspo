using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace Application.DTOs.Assignment;

public class AssignmentDTO
{
	[Required]
	[JsonPropertyName("id")]
	public string Id { get; set; } = string.Empty;
	[Required]
	[JsonPropertyName("title")]
	public string Title { get; set; } = string.Empty;
	[Required]
	[JsonPropertyName("description")]
	public string Description { get; set; } = string.Empty;
	[Required]
	[JsonPropertyName("author")]
	public string AuthorName { get; set; } = string.Empty;
	[JsonPropertyName("max_grade")]
	public int MaxGrade { get; set; }
	[Required]
	[JsonPropertyName("due_date")]
	public DateTime DueDate { get; set; }
	[JsonPropertyName("visible")]
	[JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
	public bool? IsVisible { get; set; } = null;
	[JsonPropertyName("submitted")]
	[JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
	public bool? Submitted { get; set; } = null;
	[JsonPropertyName("grade")]
	[JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
	public int? Grade { get; set; } = null;
}
