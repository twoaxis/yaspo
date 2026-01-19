using Domain.Entities;

namespace Domain.Interfaces
{
    public interface IAssignmentRepository
    {
        Task<List<Assignment>> GetAssignmentsByClassId(string classId);
        Task CreateAssignment(string assignmentId, string classId, string title, string description, DateTime createdAt, int maxGrade, DateTime dueDate,  string authorId);
        Task UpdateAssignment(string id, string title, string description, DateTime dueDate, int maxGrade, string userId);
        Task DeleteAssignment(string id);
        Task<Assignment?> GetAssignment(string assignmentId);
    }
}
