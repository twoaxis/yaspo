using System.Collections.Generic;
using System.Threading.Tasks;
using Domain.Entities;

namespace Domain.Interfaces;

public interface IAIProvider
{
    Task<List<Question>> GenerateQuizQuestionsAsync(string prompt);
    Task<int> GradeWrittenAnswerAsync(string questionTitle, string modelAnswer, string studentAnswer, int maxPoints);
}
