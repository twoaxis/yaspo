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
}
