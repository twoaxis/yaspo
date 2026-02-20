using Domain.Entities;

namespace Domain.Interfaces;

public interface IPasswordResetTokenRepository
{
    Task Create(string id, string userId, string code, DateTime expiredAt);
    Task<PasswordResetToken?> GetLatestByUserId(string userId);
    Task DeleteByUserId(string userId);
}


