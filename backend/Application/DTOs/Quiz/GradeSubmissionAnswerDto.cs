using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace Application.DTOs.Quiz;

public class GradeSubmissionAnswerDto
{
    [JsonPropertyName("score")]
    public int Score { get; set; }
}