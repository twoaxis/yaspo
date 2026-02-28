using Domain.Entities;
using Domain.Interfaces;
using Microsoft.EntityFrameworkCore;

namespace Data.Repositories;

public class PasswordResetTokenRepository(AppDbContext appDbContext) : IPasswordResetTokenRepository
{
    private readonly AppDbContext _context = appDbContext;

    public async Task CreateResetPassword(string id, string userId, string code, DateTime expiredAt)
    {
        _context.PasswordResetTokens.Add(new PasswordResetToken
        {
            Id = id,
            UserId = userId,
            Code = code,
            ExpiredAt = expiredAt
        });

        await _context.SaveChangesAsync();
    }

    public async Task<PasswordResetToken?> GetLatestByUserId(string userId)
    {
        return await _context.PasswordResetTokens
            .Where(t => t.UserId == userId)
            .OrderByDescending(t => t.ExpiredAt)
            .FirstOrDefaultAsync();
    }

    public async Task DeleteByUserId(string userId)
    {
        await _context.PasswordResetTokens
            .Where(t => t.UserId == userId)
            .ExecuteDeleteAsync();
    }
}
