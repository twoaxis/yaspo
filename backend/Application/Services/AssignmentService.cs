
using Application.DTOs.Assignment;
using Domain.Exceptions;
using Domain.Interfaces;
using System.Collections.Generic;
using System.Linq;

namespace Application.Services
{
    public class AssignmentService(IAssignmentRepository assignmentRepository, IClassRepository classRepository)
    {
        private readonly IAssignmentRepository _assignmentRepository = assignmentRepository;
        private readonly IClassRepository _classRepository = classRepository;

        public async Task<string> CreateAssignment(string tenantId, string title, string description, DateTime createdAt, int maxGrade, DateTime dueDate, string userId)
        {
            var uuid = Guid.NewGuid().ToString();
            var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

            

            await _assignmentRepository.CreateAssignment(uuid, classes[0].Id, title, description, createdAt, maxGrade, dueDate, userId);
            return uuid;
        }

        public async Task UpdateAssignment(string assignmentId, string title, string description, DateTime dueDate, int maxGrade, string userId)
        {
            var updated = await _assignmentRepository.UpdateAssignment(assignmentId, title, description, dueDate, maxGrade);
            if (!updated)
            {
                throw new InvalidAssignmentException();
            }
        }

        public async Task DeleteAssignment(string tenantId, string assignmentId)
        {
            await _assignmentRepository.DeleteAssignment(assignmentId);
        }
    }
}
