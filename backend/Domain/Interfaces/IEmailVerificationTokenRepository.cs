using Domain.Entities;

namespace Domain.Interfaces;

public interface IEmailVerificationTokenRepository
{
    Task CreateToken(string id, string userId, string code, DateTime expiredAt);
    Task<EmailVerificationToken?> GetLatestByUserId(string userId);
    Task DeleteByUserId(string userId);
}
