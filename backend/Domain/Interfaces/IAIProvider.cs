using System.Collections.Generic;
using System.Threading.Tasks;
using Domain.Entities;

namespace Domain.Interfaces;

public class AIGradingRequest
{
    public string AnswerId { get; set; } = string.Empty;
    public string QuestionTitle { get; set; } = string.Empty;
    public string ModelAnswer { get; set; } = string.Empty;
    public string StudentAnswer { get; set; } = string.Empty;
    public int MaxPoints { get; set; }
}

public class AIGradingResult
{
    public string AnswerId { get; set; } = string.Empty;
    public int SuggestedScore { get; set; }
}

public interface IAIProvider
{
    Task<List<Question>> GenerateQuizQuestionsAsync(string prompt);
    Task<List<AIGradingResult>> EvaluateWrittenAnswersAsync(List<AIGradingRequest> requests);
}
