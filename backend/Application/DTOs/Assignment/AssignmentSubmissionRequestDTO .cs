using System.Text.Json.Serialization;

namespace Application.DTOs.Assignment;

public class AssignmentSubmissionRequestDTO
{
	[JsonPropertyName("size")]
	public long Size { get; set; }

	[JsonPropertyName("type")]
	public string Type { get; set; } = string.Empty;
}
