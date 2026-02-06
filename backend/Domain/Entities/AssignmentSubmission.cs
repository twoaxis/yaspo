using Domain.Enums;

namespace Domain.Entities;

public class AssignmentSubmission
{
	public string Id { get; set; } = null!;

	public string FileHash { get; set; } = null!;

	public DateTime SubmittedAt { get; set; } = DateTime.UtcNow;
	public AssignmentSubmissionFileStatus FileStatus = AssignmentSubmissionFileStatus.PENDING;

	public User User { get; set; } = null!;
	public string UserId { get; set; } = null!;

	public Assignment Assignment { get; set; } = null!;
	public string AssignmentId { get; set; } = null!;

	public int? Grade { get; set; }

	public AssignmentSubmission() { }

	public AssignmentSubmission(string id, string fileHash, DateTime submittedAt, AssignmentSubmissionFileStatus fileStatus, string userId, string assignmentId, int? grade)
	{
		Id = id;
		FileHash = fileHash;
		SubmittedAt = submittedAt;
		FileStatus = fileStatus;
		UserId = userId;
		AssignmentId = assignmentId;
		Grade = grade;
	}
}
