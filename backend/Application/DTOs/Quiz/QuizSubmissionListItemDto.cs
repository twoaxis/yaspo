using System.Text.Json.Serialization;

namespace Application.DTOs.Quiz;

public class QuizSubmissionListItemDto
{
    public string Id { get; set; } = string.Empty;
    public string QuizId { get; set; } = string.Empty;
    public string StudentId { get; set; } = string.Empty;
    public string StudentName { get; set; } = string.Empty;
    public DateTime SubmittedAt { get; set; }
    public int TotalScore { get; set; }
    public bool NeedsManualGrading { get; set; }
}
