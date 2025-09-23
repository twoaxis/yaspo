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

}
