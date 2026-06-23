using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;
using Microsoft.EntityFrameworkCore;

namespace Data.Repositories;

public class UserRepository(AppDbContext appDbContext) : IUserRepository
{
    private readonly AppDbContext _context = appDbContext;
    public async Task CreateUser(string id, string name,string email, string password, UserType type, string? tenantId, DateTime createdAt, ICollection<Permission> permissions)
    {
        _context.Users.Add(new User(id, name, email, password, type, tenantId, createdAt, permissions));
        await _context.SaveChangesAsync();
    }
    public async Task UpdateUser(string id, string name,string email, string password, ICollection<Permission> permissions) 
    {
        await _context.Users
		.Where(u => u.Id == id)
		.ExecuteUpdateAsync(u => u
			.SetProperty(u => u.Name, name)
            .SetProperty(u => u.Email, email)
			.SetProperty(u => u.Password, password)
		);

        _context.Permissions.RemoveRange(
		_context.Permissions.Where(p => p.UserId == id));

		var newPermissions = permissions.Select(p => new Permission(id, p.Type)).ToList();

        await _context.Permissions.AddRangeAsync(newPermissions);
        await _context.SaveChangesAsync();

    }

    public async Task SetUserPassword(string userId, string hashedPassword)
    {
        await _context.Users
            .Where(u => u.Id == userId)
            .ExecuteUpdateAsync(u => u.SetProperty(u => u.Password, hashedPassword));
    }

    public async Task SetEmailVerified(string userId, bool verified)
    {
        await _context.Users
            .Where(u => u.Id == userId)
            .ExecuteUpdateAsync(u => u.SetProperty(u => u.IsEmailVerified, verified));
    }

	public async Task<User?> GetUserByEmail(string email)
	{
		return await _context.Users
					.Include(u => u.Permissions)
					.Include(u => u.Tenant)
					.FirstOrDefaultAsync(u => u.Email == email);
	}
	public async Task<User?> GetUserById(string id)
	{
		return await _context.Users
					.Include(u => u.Permissions)
					.Include(u => u.Tenant)
					.Include(u => u.Classes)
					.FirstOrDefaultAsync(u => u.Id == id);
	}
	public async Task<List<User>> GetUsersByIds(IEnumerable<string> ids)
	{
		return await _context.Users
					.Include(u => u.Permissions)
					.Include(u => u.Tenant)
					.Where(u => ids.Contains(u.Id)).ToListAsync();
	}
	public async Task<List<User>> GetUsersByEmails(IEnumerable<string> emails)
	{
		return await _context.Users
					.Include(u => u.Permissions)
					.Include(u => u.Tenant)
					.Where(u => emails.Contains(u.Email)).ToListAsync();
	}
	public async Task SetUserTenant(string userId, string? tenantId)
	{
		await _context.Users
			.Where(u => u.Id == userId)
			.ExecuteUpdateAsync(u => u.SetProperty(u => u.TenantId, tenantId));

	}
	public async Task SetUserName(string userId, string name)
	{
		await _context.Users
			.Where(u => u.Id == userId)
			.ExecuteUpdateAsync(u => u.SetProperty(u => u.Name, name));
	}

	public async Task DeleteUsersByTenantId(string tenantId)
	{
		await _context.Users
			.Where(u => u.TenantId == tenantId)
			.ExecuteDeleteAsync();
	}

	public async Task AddUserToClass(string userId, string classId)
	{
		try
		{
			await _context.Database.ExecuteSqlRawAsync(
				"INSERT INTO user_classes (user_id, class_id) VALUES ({0}, {1})",
				userId,
				classId
			);
		}
		catch (Exception)
		{
		}
	}
	public async Task DeleteUser(string id)
	{
		await _context.Users
			.Where(u => u.Id == id)
			.ExecuteDeleteAsync();
	}

	public async Task<List<User>> GetAllStudentsByTenantId(string tenantId)
	{
		return await _context.Users
			.Where(u => u.TenantId == tenantId)
			.Where(u => u.Type == UserType.STUDENT)
			.Include(p =>p.Permissions)
			.ToListAsync();
	}
	public async Task<List<User>> GetAllStaffByTenantId(string tenantId)
	{
		return await _context.Users
			.Where(u => u.TenantId == tenantId)
			.Where(u => u.Type == UserType.STAFF)
			.Include(p =>p.Permissions)
			.ToListAsync();
	}

	public async Task RemoveUserFromClass(string userId, string classId)
	{
		var user = await _context.Users
		.Include(u => u.Classes.Where(c => c.Id == classId))
		.FirstOrDefaultAsync(u => u.Id == userId);

		if (user != null && user.Classes.Count != 0)
		{
			var classToRemove = user.Classes.First();
			user.Classes.Remove(classToRemove);

			await _context.SaveChangesAsync();
		}
	}

	public async Task SetUserClasses(string userId, IEnumerable<string> classIds)
	{
		var user = await _context.Users
			.Include(u => u.Classes)
			.FirstOrDefaultAsync(u => u.Id == userId);

		if (user == null) return;

		user.Classes.Clear();

		var classes = await _context.Classes
			.Where(c => classIds.Contains(c.Id))
			.ToListAsync();

		foreach (var c in classes)
		{
			user.Classes.Add(c);
		}

		await _context.SaveChangesAsync();
	}

	public async Task<bool> IsUserInClass(string userId, string classId)
	{
		return await _context.Users
			.AnyAsync(u => u.Id == userId && u.Classes.Any(c => c.Id == classId));
	}
}
 