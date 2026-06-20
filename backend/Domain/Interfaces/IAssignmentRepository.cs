using Domain.Entities;
using Domain.Enums;

namespace Domain.Interfaces
{
    public interface IAssignmentRepository
    {
        Task<List<Assignment>> GetAssignmentsByClassId(string classId);
        Task CreateAssignment(string assignmentId, string classId, string title, string description, DateTime createdAt, int maxGrade, DateTime dueDate, string authorId, bool isVisible);
        Task UpdateAssignment(string id, string title, string description, DateTime dueDate, int maxGrade, bool isVisible);
        Task DeleteAssignment(string id);
        Task<Assignment?> GetAssignment(string assignmentId);

		Task CreateSubmission(string submissionId, string assignmentId, string studentId, string fileHash, DateTime submittedAt, AssignmentSubmissionFileStatus fileStatus, int? grade);

		Task<AssignmentSubmission?> GetSubmissionByUserId(string assignmentId, string userId);
		Task<List<AssignmentSubmission>> GetSubmissionsForAssignmentsByUser(List<string> assignmentIds, string userId);
		Task<AssignmentSubmission?> GetSubmissionById(string assignmentId, string submissionId);
        Task<List<AssignmentSubmission>> GetSubmissionsByAssignmentId(string assignmentId);
		Task UpdateSubmissionFileStatus(string submissionId, AssignmentSubmissionFileStatus fileStatus);
		Task GradeSubmission(string submissionId, int grade);

	}
}
