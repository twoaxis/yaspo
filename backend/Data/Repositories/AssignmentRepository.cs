

using Domain.Entities;
using Domain.Interfaces;
using Microsoft.EntityFrameworkCore;
using System.Collections.Generic;

namespace Data.Repositories
{
    public class AssignmentRepository : IAssignmentRepository
    {
        private readonly AppDbContext _context;
        public AssignmentRepository(AppDbContext context)
        {
            _context = context;
        }
        public async Task CreateAssignment(string assignmentId, string classId, string title, string description, DateTime createdAt, int maxGrade, DateTime dueDate, string authorId)
        {
            _context.Assignments.Add(new Assignment(title, description, createdAt, maxGrade, dueDate, classId, authorId) { Id = assignmentId });
            await _context.SaveChangesAsync();
        }
        public async Task<bool> UpdateAssignment(string id, string title, string description, DateTime dueDate, int maxGrade)
        {
            var assignment = await _context.Assignments.FindAsync(id);
            if (assignment != null)
            {
                assignment.Title = title;
                assignment.Description = description;
                assignment.DueDate = dueDate;
                assignment.MaxGrade = maxGrade;
                await _context.SaveChangesAsync();
                return true;
            }
            return false;
        }
        public async Task DeleteAssignment(string id)
        {
            await _context.Assignments.Where(a => a.Id == id).ExecuteDeleteAsync();
        }

       
    }
}
