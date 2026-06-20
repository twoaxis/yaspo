using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace Application.DTOs.Quiz;

public class UpdateQuestionDto
{
    [JsonPropertyName("title")]
    public string Title { get; set; } = null!;
    [JsonPropertyName("type")]
    public Domain.Enums.QuestionType Type { get; set; } = Domain.Enums.QuestionType.MultipleChoice;
    [JsonPropertyName("model_answer")]
    public string? ModelAnswer { get; set; }
    [JsonPropertyName("correct_answer")]
    public int CorrectAnswer { get; set; }
    [JsonPropertyName("points")]
    [Range(1, int.MaxValue)]
    public int Points { get; set; } = 1;

    [MinLength(2)]
    [JsonPropertyName("answers")]
    public List<string> Answers { get; set; } = [];
}
