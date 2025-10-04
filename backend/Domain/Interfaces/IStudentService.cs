using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Domain.Interfaces
{
    public interface IStudentService
    {

        Task AddStudentAsync(string Name, string Email, bool AutogeneratePassword, string Password);

        Task DeleteStudentAsync(string StudentId);

    }
}
