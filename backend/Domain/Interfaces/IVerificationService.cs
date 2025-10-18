using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Domain.Interfaces
{
    public interface IVerificationService
    {
        Task<string> GenerateVerificationToken(string email);
        Task<bool> SendVerificationEmail(string email, string token);
        Task<bool> VerifyEmail(string token);

    }
}
