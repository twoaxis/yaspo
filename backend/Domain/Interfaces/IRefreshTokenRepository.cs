using Domain.Entities;

namespace Domain.Interfaces;

public interface IRefreshTokenRepository
{
	Task AddToken(string token, string userId, DateTime expiresAt);
	Task DeleteToken(string token);
	Task<RefreshToken?> GetToken(string token);
    Task<List<RefreshToken>?> GetTokensByUserId(string userId);

}
