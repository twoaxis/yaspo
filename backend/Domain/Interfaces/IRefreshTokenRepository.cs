namespace Domain.Interfaces;

public interface IRefreshTokenRepository
{
	Task AddToken(string token, string userId, DateTime expiresAt);
	Task DeleteToken(string token);


	Task<bool> DoesTokenExist(string token);

}
