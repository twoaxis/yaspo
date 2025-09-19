using Domain.Enums;
using Domain.Interfaces;
using Domain.Entities;

namespace Data.Repositories;

public class TenantRepository(AppDbContext appDbContext) : ITenantRepository
{
	private readonly AppDbContext _context = appDbContext;

	public async Task CreateTenant(string id, string name, TenantType type)
	{
		_context.Tenants.Add(new Tenant(id, name, type));
		await _context.SaveChangesAsync();
	}
}
