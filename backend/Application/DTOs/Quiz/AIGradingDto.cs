using System.Collections.Generic;

namespace Application.DTOs.Quiz;

public class AIGradingRequestDto
{
    public string QuestionId { get; set; } = string.Empty;
    public string AnswerId { get; set; } = string.Empty;
    public string QuestionTitle { get; set; } = string.Empty;
    public string ModelAnswer { get; set; } = string.Empty;
    public string StudentAnswer { get; set; } = string.Empty;
    public int MaxPoints { get; set; }
}

public class AIGradingResponseDto
{
    public string AnswerId { get; set; } = string.Empty;
    public int SuggestedScore { get; set; }
}
