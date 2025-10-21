
using Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace Data.Repositories
{
    public class AnnouncementRepository : IAnnouncementRepository
    {
        private readonly AppDbContext _context;
        public AnnouncementRepository(AppDbContext context)
        {
            _context = context;
        }
        //public async Task<IEnumerable<Announcement>> GetAnnouncementByClass(string ClassId)
        //{
        //    return await _context.announcements
        //        .Where(a => a.ClassId == ClassId )
        //        .OrderByDescending(a => a.CreatedAt)
        //        .ToListAsync();
        //}
        public async Task<Announcement> GetAnnouncementById(int id)
        {
            return await _context.announcements
                .FindAsync(id);
        }
        public async Task CreateAnnouncement(Announcement announcement)
        {
            announcement.CreatedAt = DateTime.UtcNow;
            _context.announcements.Add(announcement);
            await _context.SaveChangesAsync();
        }
        public async Task DeleteAnnouncement(Announcement announcement)
        {
            //var announcement = _context.announcements.Find(announcement.Id);

            if (announcement != null)
            {
                _context.announcements.Remove(announcement);
                _context.SaveChanges();
            }
        }
    }
}
