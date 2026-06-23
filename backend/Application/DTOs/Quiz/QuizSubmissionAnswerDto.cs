namespace Application.DTOs.Quiz;

public class QuizSubmissionAnswerDto
{
	public string QuestionId { get; set; } = string.Empty;
	public int SelectedAnswerIndex { get; set; }
	public string? WrittenAnswer { get; set; }
	public int? PointsAwarded { get; set; }

}
