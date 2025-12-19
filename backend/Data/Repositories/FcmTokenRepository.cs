using Domain.Entities;
using Domain.Interfaces;
using Microsoft.EntityFrameworkCore;

namespace Data.Repositories;
public class FcmTokenRepository(AppDbContext appDbContext) : IFcmTokenRepository
{
    private readonly AppDbContext _context = appDbContext;
    public async Task AddToken(string userId, string token)
    {
        _context.FcmTokens.Add(new FcmToken(userId, token));
        await _context.SaveChangesAsync();
    }

    public async Task DeleteToken(string token)
    {
        await _context.FcmTokens
            .Where(f => f.Token== token)
            .ExecuteDeleteAsync();
    }
}
