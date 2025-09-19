using Domain.Enums;

namespace Domain.Interfaces;

public interface ITenantRepository
{
	Task CreateTenant(string id, string name, TenantType type);

}
