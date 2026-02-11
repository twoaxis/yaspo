namespace Domain.Entities;

public class QuizSession
{
	public string Id { get; set; } = string.Empty;
	public string QuizId { get; set; } = string.Empty;
	public Quiz Quiz { get; set; } = null!;
	public string UserId { get; set; } = string.Empty;
	public User User { get; set; } = null!;
	public DateTime StartTime { get; set; } = DateTime.UtcNow;
	public DateTime EndTime { get; set; } = DateTime.UtcNow;

	public QuizSession() {}

	public QuizSession(string id, string quizId, string userId, DateTime startTime, DateTime endTime)
	{
		Id = id;
		QuizId = quizId;
		UserId = userId;
		StartTime = startTime;
		EndTime = endTime;
	}
}
