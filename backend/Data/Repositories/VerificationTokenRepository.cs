using Domain.Entities;
using Domain.Interfaces;
using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Data.Repositories
{
    public class VerificationTokenRepository : IVerificationTokenRepository
    {
        public readonly AppDbContext _context;
        public VerificationTokenRepository(AppDbContext context)
        {
            _context = context;
        }

        public Task AddAsync(VerificationToken token)
        {
            _context.VerificationTokens.Add(token);
            return _context.SaveChangesAsync();
        }

        public async Task<VerificationToken> GetValidTokenAsync(string token)
        {
            return await _context.VerificationTokens
            .FirstOrDefaultAsync(v => v.Token == token && v.Expiration > DateTime.UtcNow);
        }

        public async Task RemoveAsync(VerificationToken token)
        {
            _context.VerificationTokens.Remove(token);
            await _context.SaveChangesAsync();
        }
    }
}
