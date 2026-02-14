using System.Text.Json.Serialization;

namespace Application.DTOs.Quiz;

public class QuizSessionResponseDto
{
	[JsonPropertyName("id")]
    public string Id { get; set; } = null!;
    [JsonPropertyName("title")]
    public string Title { get; set; } = null!;

	[JsonPropertyName("start_time")]
	public DateTime StartTime { get; set; } = DateTime.MinValue;

	[JsonPropertyName("end_time")]
	public DateTime EndTime { get; set; } = DateTime.MinValue;

	[JsonPropertyName("questions")]
	public List<QuizSessionQuestionDto> Questions { get; set; } = [];
}
