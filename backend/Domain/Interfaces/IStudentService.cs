using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Domain.Interfaces
{
    public interface IStudentService
    {
<<<<<<< HEAD
        Task AddStudentAsync(string Name, string Email, bool AutogeneratePassword, string Password);

        Task DeleteStudentAsync(string StudentId);
=======
        Task<AddStudentResponseDTO> AddStudentAsync(AddStudentRequestDTO request, Guid tenantId, Guid currentUserId);
>>>>>>> a24be44106637f5a30a450a37c51c8a3220880c3
    }
}
