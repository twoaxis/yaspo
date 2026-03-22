using Domain.Entities;
using Domain.Interfaces;
using Microsoft.EntityFrameworkCore;
using System.Threading.Tasks;

namespace Data.Repositories;

public class ClassRepository(AppDbContext appDbContext) : IClassRepository
{
	private readonly AppDbContext _context = appDbContext;

	public async Task CreateClass(string id, string name, string tenantId)
	{
		_context.Classes.Add(new Class(id, name, tenantId));
		await _context.SaveChangesAsync();
	}

	public async Task DeleteClassesByTenantId(string tenantId)
	{
		await _context.Classes
			.Where(u => u.TenantId == tenantId)
			.ExecuteDeleteAsync();
	}

	public async Task<List<Class>> GetAllClassesByTenantId(string tenantId)
	{
		return await _context.Classes.Where(c => c.TenantId == tenantId).ToListAsync();
	}

	public async Task UpdateClassesNameByTenantId(string tenantId, string name)
	{
		await _context.Classes
			.Where(u => u.TenantId == tenantId)
			.ExecuteUpdateAsync(u => u.SetProperty(u => u.Name, name));
	}

	public async Task<Class?> GetClassById(string id, string tenantId)
	{
		return await _context.Classes.FirstOrDefaultAsync(c => c.Id == id && c.TenantId == tenantId);
	}

	public async Task DeleteClass(string id, string tenantId)
	{
		await _context.Classes
			.Where(c => c.Id == id && c.TenantId == tenantId)
			.ExecuteDeleteAsync();
	}

	public async Task UpdateClass(string id, string tenantId, string name)
	{
		await _context.Classes
			.Where(c => c.Id == id && c.TenantId == tenantId)
			.ExecuteUpdateAsync(c => c.SetProperty(c => c.Name, name));
	}
}
