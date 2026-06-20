using System.Text.Json.Serialization;

namespace Application.DTOs.Quiz;

public class QuizSubmissionAnswerDto
{
	[JsonPropertyName("question_id")]
	public string QuestionId { get; set; } = string.Empty;

	[JsonPropertyName("selected_answer_index")]
	public int? SelectedAnswerIndex { get; set; }

	[JsonPropertyName("written_answer")]
	public string? WrittenAnswer { get; set; }

	[JsonPropertyName("score")]
	public int Score { get; set; }

	[JsonPropertyName("ai_suggested_score")]
	public int? AiSuggestedScore { get; set; }

	[JsonPropertyName("is_graded")]
	public bool IsGraded { get; set; }
}
