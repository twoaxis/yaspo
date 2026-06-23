using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Text.Json.Serialization;
using System.Threading.Tasks;

namespace Application.DTOs.Quiz;

public class QuizSessionQuestionDto
{
    [JsonPropertyName("id")]
    public string Id { get; set; } = string.Empty;
    [Required]
    [JsonPropertyName("title")]
    public string Title { get; set; } = null!;
    [Required]
    [MinLength(2)]
    [JsonPropertyName("answers")]
    public List<AnswerDto> Answers { get; set; } = [];

    [JsonPropertyName("type")]
    public Domain.Enums.QuestionType Type { get; set; } = Domain.Enums.QuestionType.MultipleChoice;

}
