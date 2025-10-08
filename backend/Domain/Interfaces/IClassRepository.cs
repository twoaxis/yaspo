using Domain.Entities;

namespace Domain.Interfaces;

public interface IClassRepository
{
	Task CreateClass(string id, string name, string tenantId);
	Task<List<Class>> GetAllClassesByTenantId(string tenantId);

	Task DeleteClassesByTenantId(string tenantId);

	Task UpdateClassesNameByTenantId(string tenantId, string name);
}
