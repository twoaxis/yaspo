using Domain.Interfaces;
using Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace Data.Repositories;

public class RefreshTokenRepository(AppDbContext appDbContext) : IRefreshTokenRepository
{
	private readonly AppDbContext _context = appDbContext;

	public async Task AddToken(string token, string userId, DateTime expiresAt)
	{
		_context.RefreshTokens.Add(new RefreshToken(token, userId, expiresAt));

		await _context.SaveChangesAsync();
	}

	public async Task DeleteToken(string token)
	{
		await _context.RefreshTokens.Where(rt => rt.Token == token).ExecuteDeleteAsync();
	}

	public async Task<RefreshToken?> GetToken(string token)
	{
		return await _context.RefreshTokens.FirstOrDefaultAsync(rt => rt.Token == token);
	}

    public async Task<List<RefreshToken>?> GetTokensByUserId(string userId)
    {
        return await _context.RefreshTokens.Where(rt => rt.UserId == userId).ToListAsync();
    }
}
