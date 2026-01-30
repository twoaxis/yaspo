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
        await _context.SaveChangesAsync();
       
        await _context.Permissions.AddRangeAsync(permissions);
        await _context.SaveChangesAsync();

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
					.FirstOrDefaultAsync(u => u.Id == id);
	}
	public async Task SetUserTenant(string userId, string? tenantId)
	{
		await _context.Users
			.Where(u => u.Id == userId)
			.ExecuteUpdateAsync(u => u.SetProperty(u => u.TenantId, tenantId));

	}

	public async Task DeleteUsersByTenantId(string tenantId)
	{
		await _context.Users
			.Where(u => u.TenantId == tenantId)
			.ExecuteDeleteAsync();
	}

	public async Task AddUserToClass(string userId, string classId)
	{
		var user = await _context.Users
			.Include(u => u.Classes)
			.FirstOrDefaultAsync(u => u.Id == userId) ?? throw new UserNotFoundException();

		var classEntity = user.Classes.FirstOrDefault(c => c.Id == classId);

		if (classEntity != null)
		{
			user.Classes.Remove(classEntity);
			await _context.SaveChangesAsync();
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
}
 