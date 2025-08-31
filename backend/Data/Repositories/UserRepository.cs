using Domain.Entities;
using Domain.Enums;
using Domain.Interfaces;
using Microsoft.EntityFrameworkCore;

namespace Data.Repositories;

public class UserRepository(AppDbContext appDbContext) : IUserRepository
{
    private readonly AppDbContext _context = appDbContext;
    public async Task CreateUser(string id, string name, string email, string password, UserType type, int? tenantId)
    {
        _context.Users.Add(new User(id, name, email, password, type, tenantId));
        await _context.SaveChangesAsync();
    }
	public async Task<User?> GetUserByEmail(string email)
	{
		return await _context.Users
					.FirstOrDefaultAsync(u => u.Email == email);
	}
	public async Task<User?> GetUserById(string id)
	{
		return await _context.Users
					.FirstOrDefaultAsync(u => u.Id == id);
	}
}
