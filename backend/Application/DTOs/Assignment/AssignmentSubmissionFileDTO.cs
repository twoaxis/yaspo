using System.Text.Json.Serialization;

namespace Application.DTOs.Assignment;

public class AssignmentSubmissionFileDTO
{
	[JsonPropertyName("url")]
	public string Url { get; set; } = string.Empty;
}
