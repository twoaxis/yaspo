using Domain.Entities;
using Domain.Enums;

namespace Domain.Interfaces;

public interface ITenantRepository
{
	Task<Tenant?> GetTenantById(string id);
	Task CreateTenant(string id, string name, TenantType type, string plan, DateTime nextPaymentDate);
	Task DeleteTenant(string id);
	Task SetTenantName(string tenantId, string name);
	Task<PaymentCard?> GetPaymentCardByTenantId(string tenantId);
	Task SetPaymentCard(string tenantId, PaymentCard card);
	Task UpdatePlan(string tenantId, string plan);
	Task CancelSubscription(string tenantId);
	Task<List<Tenant>> GetActiveTenantsWithPassedPaymentDate(DateTime currentDate);
	Task UpdateNextPaymentDate(string tenantId, DateTime newDate);
}
