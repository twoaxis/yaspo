namespace Domain.Interfaces;

public interface IClassRepository
{
	Task CreateClass(string id, string name, string tenantId);
}
