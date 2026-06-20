using Domain.Entities;
using Domain.Enums;
using Domain.Interfaces;
using Microsoft.EntityFrameworkCore;

namespace Data.Repositories;

public class AssignmentRepository(AppDbContext context) : IAssignmentRepository
{
    private readonly AppDbContext _context = context;

	public async Task<List<Assignment>> GetAssignmentsByClassId(string classId)
	{
		return await _context.Assignments
			.Where(a => a.ClassId == classId)
			.Include(a => a.Author)
			.OrderByDescending(a => a.CreatedAt)
			.ToListAsync();
	}
	public async Task CreateAssignment(string assignmentId, string classId, string title, string description, DateTime createdAt, int maxGrade, DateTime dueDate, string authorId, bool isVisible)
    {
        _context.Assignments.Add(new Assignment(title, description, createdAt, maxGrade, dueDate, classId, authorId, isVisible) { Id = assignmentId });
        await _context.SaveChangesAsync();
    }
    public async Task UpdateAssignment(string id, string title, string description, DateTime dueDate, int maxGrade, bool isVisible)
    {
        var rows = await _context.Assignments
            .Where(a => a.Id == id)
            .ExecuteUpdateAsync(a => a
                .SetProperty(b => b.Title, title)
                .SetProperty(b => b.Description, description)
                .SetProperty(b => b.DueDate, dueDate)
                .SetProperty(b => b.MaxGrade, maxGrade)
                .SetProperty(b => b.IsVisible, isVisible)
            );
    }
    public async Task DeleteAssignment(string id)
    {
        await _context.Assignments.Where(a => a.Id == id).ExecuteDeleteAsync();
    }
    public async Task<Assignment?> GetAssignment(string assignmentId)
    {
        return await _context.Assignments
            .FirstOrDefaultAsync(a => a.Id == assignmentId);
    }

	public async Task CreateSubmission(string submissionId, string assignmentId, string studentId, string fileHash, DateTime submittedAt, AssignmentSubmissionFileStatus fileStatus, int? grade)
	{
		_context.AssignmentSubmissions.Add(new AssignmentSubmission(submissionId, fileHash, submittedAt, fileStatus, studentId, assignmentId, grade));
		await _context.SaveChangesAsync();
	}

	public async Task<AssignmentSubmission?> GetSubmissionByUserId(string assignmentId, string userId)
	{
		return await _context.AssignmentSubmissions
			.Where(s => s.AssignmentId == assignmentId && s.UserId == userId)
			.FirstOrDefaultAsync();
	}

	public async Task<List<AssignmentSubmission>> GetSubmissionsForAssignmentsByUser(List<string> assignmentIds, string userId)
	{
		return await _context.AssignmentSubmissions
			.Where(s => assignmentIds.Contains(s.AssignmentId) && s.UserId == userId)
			.ToListAsync();
	}

	public async Task<AssignmentSubmission?> GetSubmissionById(string assignmentId, string submissionId)
	{
		return await _context.AssignmentSubmissions.Where(s => s.AssignmentId == assignmentId && s.Id == submissionId).FirstOrDefaultAsync();
	}

    public async Task<List<AssignmentSubmission>> GetSubmissionsByAssignmentId(string assignmentId)
    {
        return await _context.AssignmentSubmissions
            .Where(s => s.AssignmentId == assignmentId)
            .Include(s => s.User)
            .ToListAsync();
    }

	public async Task UpdateSubmissionFileStatus(string submissionId, AssignmentSubmissionFileStatus fileStatus)
	{
		await _context.AssignmentSubmissions.Where(s => s.Id == submissionId).ExecuteUpdateAsync(s => s.SetProperty(a => a.FileStatus, fileStatus));
	}

	public async Task GradeSubmission(string submissionId, int grade)
	{
		await _context.AssignmentSubmissions.Where(s => s.Id == submissionId).ExecuteUpdateAsync(s => s.SetProperty(a => a.Grade, grade));
	}
}
