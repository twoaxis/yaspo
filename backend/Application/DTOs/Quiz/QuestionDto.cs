using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Text.Json.Serialization;
using System.Threading.Tasks;
using Domain.Enums;

namespace Application.DTOs.Quiz;

public class QuestionDto
{
    [JsonPropertyName("id")]
    public string Id { get; set; } = string.Empty;
    [Required]
    [JsonPropertyName("title")]
    public string Title { get; set; } = null!;
    [Required]
    [JsonPropertyName("correct_answer_index")]
    public int CorrectAnswerIndex { get; set; }
    [Required]
    [JsonPropertyName("points")]
    public int points { get; set; }
    
    [JsonPropertyName("type")]
    public QuestionType Type { get; set; } = QuestionType.MultipleChoice;

    [JsonPropertyName("model_answer")]
    public string? ModelAnswer { get; set; }
    [Required]
    [JsonPropertyName("answers")]
    public List<AnswerDto> Answers { get; set; } = new();

}
