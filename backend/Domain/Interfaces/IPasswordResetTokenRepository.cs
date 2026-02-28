using Domain.Entities;

namespace Domain.Interfaces;

public interface IPasswordResetTokenRepository
{
    Task CreateResetPassword(string id, string userId, string code, DateTime expiredAt);
    Task<PasswordResetToken?> GetLatestByUserId(string userId);
    Task DeleteByUserId(string userId);
}
