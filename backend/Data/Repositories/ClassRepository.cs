using Domain.Entities;
using Domain.Interfaces;
using Microsoft.EntityFrameworkCore;
using System.Threading.Tasks;

namespace Data.Repositories;

public class ClassRepository(AppDbContext appDbContext) : IClassRepository
{
	private readonly AppDbContext _context = appDbContext;

	public async Task CreateClass(string id, string name)
	{
		_context.Classes.Add(new Class(id, name));
		await _context.SaveChangesAsync();
	}

	public async Task DeleteAllClasses()
	{
		await _context.Classes
			.ExecuteDeleteAsync();
	}

	public async Task<List<Class>> GetAllClasses()
	{
		return await _context.Classes.ToListAsync();
	}

	public async Task UpdateClassName(string id, string name)
	{
		await _context.Classes
			.Where(u => u.Id == id)
			.ExecuteUpdateAsync(u => u.SetProperty(u => u.Name, name));
	}

	public async Task<Class?> GetClassById(string id)
	{
		return await _context.Classes.FirstOrDefaultAsync(c => c.Id == id);
	}

	public async Task DeleteClass(string id)
	{
		await _context.Classes
			.Where(c => c.Id == id)
			.ExecuteDeleteAsync();
	}

	public async Task UpdateClass(string id, string name)
	{
		await _context.Classes
			.Where(c => c.Id == id)
			.ExecuteUpdateAsync(c => c.SetProperty(c => c.Name, name));
	}
}
