namespace Domain.Interfaces;

public interface IFcmTokenRepository
{
    Task AddToken(string userId, string token);
    Task DeleteToken(string token);
}
