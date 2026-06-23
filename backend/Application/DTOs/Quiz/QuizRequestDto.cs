using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Text.Json.Serialization;
using System.Threading.Tasks;

namespace Application.DTOs.Quiz;

public class QuizRequestDto
{
    [Required]
    [MaxLength(255)]
    [JsonPropertyName("title")]
    public string Title { get; set; } = null!;

    [JsonPropertyName("is_published")]
    public bool IsPublished { get; set; } = false;

	[JsonPropertyName("starts_at")]
	public DateTime? StartsAt { get; set; }
	[JsonPropertyName("ends_at")]
	public DateTime? EndsAt { get; set; }
	[Required]
	[JsonPropertyName("time_limit_in_minutes")]
    [Range(1, int.MaxValue)]
    public int TimeLimitInMinutes { get; set; } 

    [JsonPropertyName("auto_grade")]
    public bool AutoGrade { get; set; } = false;

    [JsonPropertyName("show_marks_at_end")]
    public bool ShowMarksAtEnd { get; set; } = true;

    [Required]
    [MinLength(1)]
    [JsonPropertyName("questions")]
    public List<CreateQuestionDto> Questions { get; set; } = new();
}
