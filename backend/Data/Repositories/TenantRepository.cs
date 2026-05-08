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

	public async Task CreateTenant(string id, string name, TenantType type, SubscriptionPlan plan, string status, DateTime? nextBillingDate, string cardBrand, string last4, string cardExpiry, string cardHolderName)
	{
		_context.Tenants.Add(new Tenant
		{
			Id = id,
			Name = name,
			Type = type,
			Plan = plan,
			SubscriptionStatus = status,
			NextBillingDate = nextBillingDate,
			CardBrand = cardBrand,
			Last4 = last4,
			CardExpiry = cardExpiry,
			CardHolderName = cardHolderName
		});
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

	public async Task UpdateSubscription(string tenantId, SubscriptionPlan plan, string status, DateTime? nextBillingDate)
	{
		await _context.Tenants
			.Where(t => t.Id == tenantId)
			.ExecuteUpdateAsync(t => t
				.SetProperty(t => t.Plan, plan)
				.SetProperty(t => t.SubscriptionStatus, status)
				.SetProperty(t => t.NextBillingDate, nextBillingDate));
	}

	public async Task UpdateCard(string tenantId, string cardBrand, string last4, string cardExpiry, string cardHolderName)
	{
		await _context.Tenants
			.Where(t => t.Id == tenantId)
			.ExecuteUpdateAsync(t => t
				.SetProperty(t => t.CardBrand, cardBrand)
				.SetProperty(t => t.Last4, last4)
				.SetProperty(t => t.CardExpiry, cardExpiry)
				.SetProperty(t => t.CardHolderName, cardHolderName));
	}
}
