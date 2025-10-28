using Domain.Entities;
using Domain.Interfaces;
using Microsoft.EntityFrameworkCore;

namespace Data.Repositories;

public class GradeSheetRepository(AppDbContext appDbContext) : IGradeSheetRepository
{
	private readonly AppDbContext _context = appDbContext;

	public async Task CreateGradeSheet(string id, string name, string classId, bool isVisible)
	{
		_context.GradeSheets.Add(new GradeSheet(id, name, isVisible, classId, DateTime.UtcNow, []));
		await _context.SaveChangesAsync();
	}

	public async Task DeleteGradeSheet(string id)
	{
		await _context.GradeSheets.Where(a => a.Id == id).ExecuteDeleteAsync();
	}

	public async Task<GradeSheet?> GetGradeSheet(string id)
	{
		return await _context.GradeSheets.FirstOrDefaultAsync(u => u.Id == id);
	}
}
