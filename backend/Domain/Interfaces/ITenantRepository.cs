using Domain.Entities;
using Domain.Enums;

namespace Domain.Interfaces;

public interface ITenantRepository
{
	Task<Tenant?> GetTenantById(string id);
	Task CreateTenant(string id, string name, TenantType type ,string planId);
	Task DeleteTenant(string id);
	Task SetTenantName(string tenantId, string name);
}
