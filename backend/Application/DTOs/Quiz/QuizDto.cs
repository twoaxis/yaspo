using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Text.Json.Serialization;
using System.Threading.Tasks;

namespace Application.DTOs.Quiz;

public class QuizDto
{

    [JsonPropertyName("id")]
    public string Id { get; set; } = string.Empty;

    [Required]
    [MaxLength(255)]
    [JsonPropertyName("title")]
    public string Title { get; set; } = null!;

	[JsonPropertyName("total_points")]
	public int TotalPoints { get; set; }

	[JsonPropertyName("is_published")]
    public bool IsPublished { get; set; } = false;

	[JsonPropertyName("starts_at")]
	public DateTime? StartsAt { get; set; }

	[JsonPropertyName("ends_at")]
	public DateTime? EndsAt { get; set; }

	[JsonPropertyName("time_limit_in_minutes")]
    public int TimeLimitInMinutes { get; set; } = 0;

    [JsonPropertyName("auto_grade")]
    public bool AutoGrade { get; set; }

    [JsonPropertyName("show_marks_at_end")]
    public bool ShowMarksAtEnd { get; set; }

    [Required]
    [MinLength(1)]
    [JsonPropertyName("questions")]
    public List<QuestionDto> Questions { get; set; } = new();
}
