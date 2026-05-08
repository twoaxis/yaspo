using Domain.Entities;
using Domain.Enums;

namespace Domain.Interfaces;

public interface ITenantRepository
{
	Task<Tenant?> GetTenantById(string id);
	Task CreateTenant(string id, string name, TenantType type, SubscriptionPlan plan, string status, DateTime? nextBillingDate, string cardBrand, string last4, string cardExpiry, string cardHolderName);
	Task DeleteTenant(string id);
	Task SetTenantName(string tenantId, string name);
	Task UpdateSubscription(string tenantId, SubscriptionPlan plan, string status, DateTime? nextBillingDate);
	Task UpdateCard(string tenantId, string cardBrand, string last4, string cardExpiry, string cardHolderName);
}
