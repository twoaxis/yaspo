using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Text.Json.Serialization;
using System.Threading.Tasks;

namespace Application.DTOs.Quiz;

public class UpdateQuizRequestDto
{
   
    [MaxLength(255)]
    [JsonPropertyName("title")]
    public string Title { get; set; } = null!;
    [JsonPropertyName("is_published")]
    public bool IsPublished { get; set; } = false;

	[JsonPropertyName("starts_at")]
	public DateTime? StartsAt { get; set; }
	[JsonPropertyName("ends_at")]
	public DateTime? EndsAt { get; set; }

	[JsonPropertyName("time_limit_in_minutes")]
    [Range(1, int.MaxValue)]
    public int TimeLimitInMinutes { get; set; } 

    [JsonPropertyName("ai_grading_mode")]
    public Domain.Enums.AiGradingMode AiGradingMode { get; set; } = Domain.Enums.AiGradingMode.None;

    [MinLength(1)]
    [JsonPropertyName("questions")]
    public List<UpdateQuestionDto> Questions { get; set; } = new();
}
