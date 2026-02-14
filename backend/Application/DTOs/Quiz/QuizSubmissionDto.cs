using System.Text.Json.Serialization;

namespace Application.DTOs.Quiz;

public class QuizSubmissionDto
{
	[JsonPropertyName("answers")]
	public List<QuizSubmissionAnswerDto> Answers { get; set; } = [];
}
