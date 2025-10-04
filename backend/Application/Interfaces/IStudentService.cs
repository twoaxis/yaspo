using Application.DTOs.Student;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Domain.Interfaces
{
    public interface IStudentService
    {
        Task<AddStudentResponseDTO> AddStudentAsync(AddStudentRequestDTO request, Guid tenantId, Guid currentUserId);
    }
}
