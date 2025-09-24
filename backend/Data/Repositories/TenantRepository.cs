using Domain.Entities;
using Domain.Enums;
using Domain.Interfaces;
using Domain.Exceptions;
using Microsoft.EntityFrameworkCore;

namespace Data.Repositories;

public class TenantRepository(AppDbContext appDbContext) : ITenantRepository
{
	private readonly AppDbContext _context = appDbContext;
	public async Task<Tenant?> GetTenantById(string id)
	{
		return await _context.Tenants
					.FirstOrDefaultAsync(t => t.Id == id);
	}

	public async Task CreateTenant(string id, string name, TenantType type)
	{
		_context.Tenants.Add(new Tenant(id, name, type));
		await _context.SaveChangesAsync();
	}

	public async Task DeleteTenant(string id)
	{
		var rows = await _context.Tenants
			.Where(t => t.Id == id)
			.ExecuteDeleteAsync();

		if (rows == 0) throw new TenantNotFoundException();
	}

	public async Task SetTenantName(string tenantId, string name)
	{
		var rows = await _context.Tenants
			.Where(u => u.Id == tenantId)
			.ExecuteUpdateAsync(u => u.SetProperty(u => u.Name, name));

		if(rows == 0) throw new TenantNotFoundException();
	}

}
