using Domain.Entities;
using Domain.Enums;

namespace Domain.Interfaces;

public interface IUserRepository
{
    Task CreateUser(string id, string name, string email, string password, UserType type, DateTime createdAt, ICollection<Permission> permissions);
    Task UpdateUser(string id, string name, string email, string password,ICollection<Permission> permissions);
    Task SetUserPassword(string userId, string hashedPassword);
    Task SetEmailVerified(string userId, bool verified);
    Task<User?> GetUserByEmail(string email);
	Task<List<User>> GetAllStudents();
	Task<List<User>> GetAllStaff();
	Task<List<User>> GetUsersByIds(IEnumerable<string> ids);
	Task<List<User>> GetUsersByEmails(IEnumerable<string> emails);
	Task<User?> GetUserById(string id);
    Task SetUserName(string userId, string name);
    Task DeleteAllUsers();
    Task AddUserToClass(string userId, string classId);
    Task RemoveUserFromClass(string userId, string classId);
    Task SetUserClasses(string userId, IEnumerable<string> classIds);
    Task<bool> IsUserInClass(string userId, string classId);
	Task DeleteUser(string id);
}
