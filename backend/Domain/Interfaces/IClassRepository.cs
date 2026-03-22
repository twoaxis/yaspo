using Domain.Entities;

namespace Domain.Interfaces;

public interface IClassRepository
{
	Task CreateClass(string id, string name, string tenantId);
	Task<List<Class>> GetAllClassesByTenantId(string tenantId);

	Task DeleteClassesByTenantId(string tenantId);

	Task UpdateClassesNameByTenantId(string tenantId, string name);

	Task<Class?> GetClassById(string id, string tenantId);
	Task DeleteClass(string id, string tenantId);
	Task UpdateClass(string id, string tenantId, string name);
}
