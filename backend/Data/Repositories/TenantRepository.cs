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

	public async Task CreateTenant(string id, string name, TenantType type, string plan, DateTime nextPaymentDate)
	{
		_context.Tenants.Add(new Tenant(id, name, type, plan, nextPaymentDate));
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
	}

	public async Task<PaymentCard?> GetPaymentCardByTenantId(string tenantId)
	{
		return await _context.Set<PaymentCard>()
			.FirstOrDefaultAsync(p => p.TenantId == tenantId);
	}

	public async Task SetPaymentCard(string tenantId, PaymentCard card)
	{
		var existingCard = await GetPaymentCardByTenantId(tenantId);
		if (existingCard != null)
		{
			existingCard.CardNumber = card.CardNumber;
			existingCard.Expiry = card.Expiry;
			existingCard.Cvv = card.Cvv;
			existingCard.CardholderName = card.CardholderName;
		}
		else
		{
			card.TenantId = tenantId;
			_context.Set<PaymentCard>().Add(card);
		}
		await _context.SaveChangesAsync();
	}

	public async Task UpdatePlan(string tenantId, string plan)
	{
		await _context.Tenants
			.Where(t => t.Id == tenantId)
			.ExecuteUpdateAsync(t => t.SetProperty(p => p.Plan, plan));
	}

	public async Task CancelSubscription(string tenantId)
	{
		await _context.Tenants
			.Where(t => t.Id == tenantId)
			.ExecuteUpdateAsync(t => t.SetProperty(p => p.IsCancelled, true));
	}

	public async Task<List<Tenant>> GetActiveTenantsWithPassedPaymentDate(DateTime currentDate)
	{
		return await _context.Tenants
			.Where(t => !t.IsCancelled && t.NextPaymentDate <= currentDate)
			.ToListAsync();
	}

	public async Task UpdateNextPaymentDate(string tenantId, DateTime newDate)
	{
		await _context.Tenants
			.Where(t => t.Id == tenantId)
			.ExecuteUpdateAsync(t => t.SetProperty(p => p.NextPaymentDate, newDate));
	}
}
