

namespace Domain.Interfaces
{
    public interface IAssignmentRepository
    {
        Task CreateAssignment(string assignmentId, string classId, string title, string description, DateTime createdAt, int maxGrade, DateTime dueDate,  string authorId);
        Task<bool> UpdateAssignment(string id, string title, string description, DateTime dueDate, int maxGrade);
        Task DeleteAssignment(string id);
    }
}
