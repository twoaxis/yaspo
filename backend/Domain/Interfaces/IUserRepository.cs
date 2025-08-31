using Domain.Entities;
using Domain.Enums;

namespace Domain.Interfaces;

public interface IUserRepository
{
    Task CreateUser(string id, string name, string email, string password, UserType type, int? tenantId);
    Task<User?> GetUserByEmail(string email);
    Task<User?> GetUserById(string id);
}
