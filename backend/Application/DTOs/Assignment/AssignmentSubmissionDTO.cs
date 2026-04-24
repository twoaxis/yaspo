using System.Text.Json.Serialization;

namespace Application.DTOs.Assignment;

public class AssignmentSubmissionDTO
{
    public string Id { get; set; } = null!;
    public string StudentId { get; set; } = null!;
    public string StudentName { get; set; } = null!;
    public DateTime SubmittedAt { get; set; }

    [JsonPropertyName("grade")]
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public int? Grade { get; set; }
}
