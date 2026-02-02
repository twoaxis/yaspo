using Domain.Entities;
using Domain.Enums;
using Domain.Interfaces;
using Microsoft.EntityFrameworkCore;

namespace Data.Repositories;
public class FcmTokenRepository(AppDbContext appDbContext) : IFcmTokenRepository
{
    private readonly AppDbContext _context = appDbContext;
    public async Task AddToken(string userId, string token)
    {
		// TODO: Proper handling in the correct place, this shouldn't be done in the data layer.
		var exists = await _context.FcmTokens
			.AnyAsync(t => t.Token == token);

		if (exists)
			return;

		_context.FcmTokens.Add(new FcmToken(userId, token));
		await _context.SaveChangesAsync();
	}

    public async Task DeleteToken(string token)
    {
        await _context.FcmTokens
            .Where(f => f.Token== token)
            .ExecuteDeleteAsync();
    }

	public async Task<List<string>> GetStudentsTokensByClassId(string classId)
	{
		return await _context.FcmTokens
			.Where(token => 
			token.User.Type == UserType.STUDENT &&
			token.User.Classes.Any(c => c.Id == classId
		)).Select(token => token.Token).ToListAsync();}
	public async Task<List<string>> GetStudentsTokensWithIdByClassId(string classId, List<string> ids)
	{
		return await _context.FcmTokens.Where(token =>
			token.User.Type == UserType.STUDENT &&
			token.User.Classes.Any(c => c.Id == classId)&&
			ids.Contains(token.UserId)
		).Select(token => token.Token).ToListAsync();
	}

	public async Task<FcmToken?> GetToken(string token)
	{
		return await _context.FcmTokens
				.FirstOrDefaultAsync(u => u.Token == token);
	}
}
