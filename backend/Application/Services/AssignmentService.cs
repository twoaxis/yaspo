
using Application.DTOs.Assignment;
using Domain.Interfaces;
using System.Collections.Generic;
using System.Linq;

namespace Application.Services
{
    public class AssignmentService(IAssignmentRepository assignmentRepository, IClassRepository classRepository)
    {
        private readonly IAssignmentRepository _assignmentRepository = assignmentRepository;
        private readonly IClassRepository _classRepository = classRepository;

        public async Task<string> CreateAssignmentAsync(CreateAssignmentDTO dto, string userId)
        {
            var assignmentId = Guid.NewGuid().ToString();
            await _assignmentRepository.CreateAssignment(assignmentId, dto.Title, dto.Description, DateTime.UtcNow, dto.MaxGrade, dto.DueDate, dto.ClassId, userId);
            return assignmentId;
        }

        public async Task UpdateAssignmentAsync(string assignmentId, UpdateAssignmentDTO dto, string userId)
        {
            var updated = await _assignmentRepository.UpdateAssignment(assignmentId, dto.Title, dto.Description, dto.DueDate, dto.MaxGrade);
            if (!updated)
            {
                throw new KeyNotFoundException($"Assignment {assignmentId} not found.");
            }
        }

        public async Task DeleteAssignmentAsync(string assignmentId)
        {
            await _assignmentRepository.DeleteAssignment(assignmentId);
        }
    }
}
