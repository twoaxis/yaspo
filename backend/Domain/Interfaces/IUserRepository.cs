using Domain.Entities;
using Domain.Enums;

namespace Domain.Interfaces;

public interface IUserRepository
{
    Task CreateUser(string id, string name, string email, string password, UserType type, string? tenantId, DateTime createdAt, ICollection<Permission> permissions);
    Task UpdateUser(string id, string name, string email, string password,ICollection<Permission> permissions);
    Task SetUserPassword(string userId, string hashedPassword);
    Task SetEmailVerified(string userId, bool verified);
    Task<User?> GetUserByEmail(string email);
	Task<List<User>> GetAllStudentsByTenantId(string tenantId);
	Task<List<User>> GetAllStaffByTenantId(string tenantId);
	Task<List<User>> GetUsersByIds(IEnumerable<string> ids);
	Task<List<User>> GetUsersByEmails(IEnumerable<string> emails);
	Task<User?> GetUserById(string id);
    Task SetUserTenant(string userId, string tenantId);
    Task SetUserName(string userId, string name);
    Task DeleteUsersByTenantId(string tenantId);
    Task AddUserToClass(string userId, string classId);
    Task RemoveUserFromClass(string userId, string classId);
    Task SetUserClasses(string userId, IEnumerable<string> classIds);
    Task<bool> IsUserInClass(string userId, string classId);
	Task DeleteUser(string id);
}
