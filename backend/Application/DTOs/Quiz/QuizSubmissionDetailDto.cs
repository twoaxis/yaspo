using System.Text.Json.Serialization;

namespace Application.DTOs.Quiz;

public class QuizSubmissionDetailDto : QuizSubmissionListItemDto
{
    public List<QuizSubmissionAnswerDto> Answers { get; set; } = [];
}
