using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Text.Json.Serialization;
using System.Threading.Tasks;

namespace Application.DTOs.Quiz;

public class QuizResponseDto
{
   [JsonPropertyName("id")]
    public string Id { get; set; } = null!;
    [JsonPropertyName("title")]
    public string Title { get; set; } = null!;
	[JsonPropertyName("total_points")]
	public int TotalPoints { get; set; }
	[JsonPropertyName("is_published")]
    public bool IsPublished { get; set; }
    [JsonPropertyName("questions_count")]
    public int QuestionsCount { get; set; }
    [JsonPropertyName("has_taken")]
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public bool? HasTaken { get; set; }
    [JsonPropertyName("starts_at")]
    public DateTime? StartsAt { get; set; }
    [JsonPropertyName("ends_at")]
    public DateTime? EndsAt { get; set; }
    [JsonPropertyName("auto_grade")]
    public bool AutoGrade { get; set; }
    [JsonPropertyName("show_marks_at_end")]
    public bool ShowMarksAtEnd { get; set; }
}
