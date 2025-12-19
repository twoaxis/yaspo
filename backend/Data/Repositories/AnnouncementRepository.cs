using Domain.Entities;
using Domain.Interfaces;
using Microsoft.EntityFrameworkCore;
using System.Xml.Linq;

namespace Data.Repositories;

public class AnnouncementRepository(AppDbContext appDbContext) : IAnnouncementRepository
{
	private readonly AppDbContext _context = appDbContext;

	public async Task<List<Announcement>> GetAnnouncementsByClassId(string classId)
	{
		return await _context.Announcements
			.Where(a => a.ClassId == classId)
			.Include(a => a.Author)
			.OrderByDescending(a => a.CreatedAt)
			.ToListAsync();
	}
	public async Task CreateAnnouncement(string announcementId, string classId, string content, string authorId, DateTime createdAt)
	{
		_context.Announcements.Add(new Announcement(announcementId, content, classId, authorId, createdAt));
		await _context.SaveChangesAsync();
	}

	public async Task DeleteAnnouncement(string id)
	{
		await _context.Announcements.Where(a => a.Id == id).ExecuteDeleteAsync();
	}
	
	public async Task<Announcement?> GetAnnouncementById(string announcementId)
	{
		return await _context.Announcements
					.FirstOrDefaultAsync(u => u.Id == announcementId);
	}
}
