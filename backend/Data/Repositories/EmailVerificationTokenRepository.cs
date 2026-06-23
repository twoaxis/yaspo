using Domain.Entities;
using Domain.Interfaces;
using Microsoft.EntityFrameworkCore;

namespace Data.Repositories;

public class EmailVerificationTokenRepository(AppDbContext appDbContext) : IEmailVerificationTokenRepository
{
    private readonly AppDbContext _context = appDbContext;

    public async Task CreateToken(string id, string userId, string code, DateTime expiredAt)
    {
        _context.EmailVerificationTokens.Add(new EmailVerificationToken
        {
            Id = id,
            UserId = userId,
            Code = code,
            ExpiredAt = expiredAt
        });

        await _context.SaveChangesAsync();
    }

    public async Task<EmailVerificationToken?> GetLatestByUserId(string userId)
    {
        return await _context.EmailVerificationTokens
            .Where(t => t.UserId == userId)
            .OrderByDescending(t => t.ExpiredAt)
            .FirstOrDefaultAsync();
    }

    public async Task DeleteByUserId(string userId)
    {
        await _context.EmailVerificationTokens
            .Where(t => t.UserId == userId)
            .ExecuteDeleteAsync();
    }
}
