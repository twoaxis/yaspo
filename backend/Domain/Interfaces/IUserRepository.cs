using Domain.Entities;
using Domain.Enums;

namespace Domain.Interfaces;

public interface IUserRepository
{
    Task CreateUser(User user);
    Task<User?> GetUserByEmail(string email);
    Task<User?> GetUserById(string id);
    Task SetUserTenant(string userId, string tenantId);
    Task DeleteUsersByTenantId(string tenantId);
}
