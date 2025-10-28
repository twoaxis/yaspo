using Domain.Entities;
using Domain.Exceptions;
using Domain.Interfaces;
using Microsoft.EntityFrameworkCore;
using System.Xml.Linq;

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

	public async Task<List<GradeSheet>> GetGradeSheetsByClassId(string classId)
	{
		return await _context.GradeSheets
			.Where(a => a.ClassId == classId)
			.OrderByDescending(a => a.CreatedAt)
			.ToListAsync();
	}

	public async Task SetGradeSheetVisibility(string id, bool visible)
	{
		var rows = await _context.GradeSheets
			.Where(s => s.Id == id)
			.ExecuteUpdateAsync(s => s.SetProperty(s => s.IsVisible, visible));

		if (rows == 0) throw new GradeSheetNotFoundException();
	}
}
