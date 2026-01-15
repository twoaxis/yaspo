using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Text.Json.Serialization;
using System.Threading.Tasks;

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

    [Required]
    [MinLength(2)]
    [JsonPropertyName("answers")]
    public List<CreateAnswerDto> Answers { get; set; } = new();
}
