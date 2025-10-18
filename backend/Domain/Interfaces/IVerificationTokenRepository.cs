using Domain.Entities;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Domain.Interfaces
{
    public interface IVerificationTokenRepository
    {
        Task<VerificationToken> GetValidTokenAsync(string token);
        Task RemoveAsync(VerificationToken token);

        Task AddAsync(VerificationToken token);
    }
}
