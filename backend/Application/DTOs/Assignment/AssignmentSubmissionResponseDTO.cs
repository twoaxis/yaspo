using System.Text.Json.Serialization;

namespace Application.DTOs.Assignment;

public class AssignmentSubmissionResponseDTO
{
	[JsonPropertyName("upload_url")]
	public string UploadUrl { get; set; } = string.Empty;
}
