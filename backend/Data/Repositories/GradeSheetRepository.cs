using Domain.Entities;
using Domain.Exceptions;
using Domain.Interfaces;
using Microsoft.EntityFrameworkCore;

namespace Data.Repositories;

public class GradeSheetRepository(AppDbContext appDbContext) : IGradeSheetRepository
{
	private readonly AppDbContext _context = appDbContext;

	public async Task AddStudentRecord(string id, string gradeSheetId, string studentId, string grade)
	{
		_context.GradeRecords.Add(new GradeRecord(id, gradeSheetId, studentId, grade));
		await _context.SaveChangesAsync();
	}

	public async Task AddStudentRecords(IEnumerable<GradeRecord> records)
	{
		await _context.GradeRecords.AddRangeAsync(records);
		await _context.SaveChangesAsync();
	}

	public async Task CreateGradeSheet(string id, string name, string classId, bool isVisible)
	{
		_context.GradeSheets.Add(new GradeSheet(id, name, isVisible, classId, DateTime.UtcNow, []));
		await _context.SaveChangesAsync();
	}

	public async Task DeleteGradeSheet(string id)
	{
		await _context.GradeSheets.Where(a => a.Id == id).ExecuteDeleteAsync();
	}

	public async Task DeleteStudentRecord(string id)
	{
		await _context.GradeRecords.Where(a => a.Id == id).ExecuteDeleteAsync();
	}

	public async Task<GradeSheet?> GetGradeSheet(string id)
	{
		return await _context.GradeSheets
			.Include(s => s.Grades)
			.FirstOrDefaultAsync(u => u.Id == id);
	}

	public async Task<List<GradeSheet>> GetGradeSheetsByClassId(string classId)
	{
		return await _context.GradeSheets
			.Where(a => a.ClassId == classId)
			.OrderByDescending(a => a.CreatedAt)
			.ToListAsync();
	}

	public async Task<GradeRecord?> GetStudentRecordByRecordId(string id)
	{
		return await _context.GradeRecords
			.FirstOrDefaultAsync(u => u.Id == id);
	}

	public async Task<GradeRecord?> GetStudentRecordByStudentId(string gradeSheetId, string studentId)
	{
		return await _context.GradeRecords
			.Where(a => a.GradeSheetId == gradeSheetId)
			.Where(a => a.StudentId == studentId)
			.FirstOrDefaultAsync();
	}

	public async Task SetGradeSheetVisibility(string id, bool visible)
	{
		var rows = await _context.GradeSheets
			.Where(s => s.Id == id)
			.ExecuteUpdateAsync(s => s.SetProperty(s => s.IsVisible, visible));

		if (rows == 0) throw new GradeSheetNotFoundException();
	}

	public async Task UpdateStudentRecord(string id, string grade)
	{
		var rows = await _context.GradeRecords
			.Where(u => u.Id == id)
			.ExecuteUpdateAsync(u => u.SetProperty(u => u.Grade, grade));
	}

	public async Task<List<GradeSheet>> GetVisibleGradeSheetsWithRecordForStudent(string classId, string studentId)
	{
		return await _context.GradeSheets
			.Where(s => s.ClassId == classId && s.IsVisible)
			.Where(s => s.Grades.Any(g => g.StudentId == studentId))
			.Include(s => s.Grades.Where(g => g.StudentId == studentId))
			.OrderByDescending(s => s.CreatedAt)
			.ToListAsync();
	}
}
