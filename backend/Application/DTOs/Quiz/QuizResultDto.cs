using System.Text.Json.Serialization;

namespace Application.DTOs.Quiz;

public class QuizResultDto
{
    [JsonPropertyName("score")]
    public int? Score { get; set; }

    [JsonPropertyName("total_points")]
    public int TotalPoints { get; set; }

    [JsonPropertyName("needsManualGrading")]
    public bool NeedsManualGrading { get; set; }
}
