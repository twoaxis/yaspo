namespace Domain.Entities;

public class QuizSubmissionAnswer
{
	public string Id { get; set; } = string.Empty;
	public string QuizSubmissionId { get; set; } = string.Empty;
	public QuizSubmission QuizSubmission { get; set; } = null!;
	public string QuestionId { get; set; } = string.Empty;
	public Question Question { get; set; } = null!;
	public int? SelectedAnswerIndex { get; set; }
	public string? WrittenAnswer { get; set; }
	public int Score { get; set; }
	public int? AiSuggestedScore { get; set; }
	public bool IsGraded { get; set; }
	public bool IsCorrect => Question.Type == Enums.QuestionType.MultipleChoice && SelectedAnswerIndex == Question.CorrectAnswerIndex;
	public QuizSubmissionAnswer() {}
	public QuizSubmissionAnswer(string id, string quizSubmissionId, string questionId, int? selectedAnswerIndex, string? writtenAnswer, int score, bool isGraded)
	{
		Id = id;
		QuizSubmissionId = quizSubmissionId;
		QuestionId = questionId;
		SelectedAnswerIndex = selectedAnswerIndex;
		WrittenAnswer = writtenAnswer;
		Score = score;
		IsGraded = isGraded;
	}
}
