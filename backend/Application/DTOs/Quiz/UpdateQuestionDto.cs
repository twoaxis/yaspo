using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Text.Json.Serialization;
using System.Threading.Tasks;

namespace Application.DTOs.Quiz;

public class UpdateQuestionDto
{
    [JsonPropertyName("title")]
    public string Title { get; set; } = null!;
    [JsonPropertyName("correct_answer")]
    public int CorrectAnswer { get; set; }
    [JsonPropertyName("points")]
    [Range(1, int.MaxValue)]
    public int points { get; set; } = 1;

    [MinLength(2)]
    [JsonPropertyName("answers")]
    public List<UpdateAnswerDto> Answers { get; set; } = new();
}
