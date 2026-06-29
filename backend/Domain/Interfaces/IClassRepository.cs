using Domain.Entities;

namespace Domain.Interfaces;

public interface IClassRepository
{
	Task CreateClass(string id, string name);
	Task<List<Class>> GetAllClasses();

	Task DeleteAllClasses();

	Task UpdateClassName(string id, string name);

	Task<Class?> GetClassById(string id);
	Task DeleteClass(string id);
	Task UpdateClass(string id, string name);
}
