using Domain.Entities;

namespace Domain.Interfaces;

public interface IFcmTokenRepository
{
    Task<FcmToken?> GetToken(string token);
    Task AddToken(string userId, string token);
    Task DeleteToken(string token);

    Task<List<string>> GetStudentsTokensByClassId(string classId);
    Task<List<string>> GetStudentsTokensWithIdByClassId(string classId, List<string> userIds);
}
