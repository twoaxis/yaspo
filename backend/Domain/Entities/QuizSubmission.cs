namespace Domain.Entities;

public class QuizSubmission
{
	public string Id { get; set; } = string.Empty;
	public string QuizId { get; set; } = string.Empty;
	public Quiz Quiz { get; set; } = null!;
	public string UserId { get; set; } = string.Empty;
	public User User { get; set; } = null!;

	public DateTime SubmittedAt { get; set; } = DateTime.UtcNow;

	public int TotalScore { get; set; } = 0;
	public bool NeedsManualGrading { get; set; } = false;
	public ICollection<QuizSubmissionAnswer> Answers { get; set; } = [];

	public QuizSubmission() {}

	public QuizSubmission(string id, string quizId, string userId, DateTime submittedAt, int totalScore)
	{
		Id = id;
		QuizId = quizId;
		UserId = userId;
		SubmittedAt = submittedAt;
		TotalScore = totalScore;
	}
}
