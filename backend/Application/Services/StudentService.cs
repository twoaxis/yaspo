using Application.DTOs.Student;
using Domain.Interfaces;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Application.Services
{
    public class StudentService : IStudentService
    {

        public Task<AddStudentResponseDTO> AddStudentAsync(AddStudentRequestDTO request, Guid tenantId, Guid currentUserId)
        {
            throw new NotImplementedException();
        }
    }
}
