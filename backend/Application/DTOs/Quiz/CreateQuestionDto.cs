using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Text.Json.Serialization;
using System.Threading.Tasks;
using Domain.Enums;

namespace Application.DTOs.Quiz;

public class CreateQuestionDto
{
    [Required]
    [JsonPropertyName("title")]
    public string Title { get; set; } = null!;

    [Required]
    [JsonPropertyName("correct_answer")]
    public int CorrectAnswer { get; set; }

    [Required]
    [Range(1, int.MaxValue)]
    [JsonPropertyName("points")]
    public int Points { get; set; } = 1;

    [JsonPropertyName("type")]
    public QuestionType Type { get; set; } = QuestionType.MultipleChoice;

    [JsonPropertyName("model_answer")]
    public string? ModelAnswer { get; set; }

	[JsonPropertyName("answers")]
	public List<string> Answers { get; set; } = [];
}
