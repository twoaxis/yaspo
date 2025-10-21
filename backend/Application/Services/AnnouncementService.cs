
using Application.DTOs.Announcement;
using Data.Repositories;
using Domain.Entities;
using Domain.Interfaces;
using System.Diagnostics;

namespace Application.Services
{
    public class AnnouncementService (IAnnouncementRepository announcementRepository ,IClassRepository classRepository)
    {
        private readonly IAnnouncementRepository _announcementRepository = announcementRepository;
        private readonly IClassRepository _classRepository = classRepository ;

        //public async Task<IEnumerable<Announcement>> GetAnnouncementsByClass(string classId)
        //{
        //    var announcements = await _announcementRepository.GetAnnouncementByClass(classId);
        //    return announcements.Select(a => new Announcement
        //    {
        //        Id = a.Id,
        //        Content = a.Content,
        //        ClassId = a.ClassId,
        //        UserId = a.UserId,
        //        CreatedAt = a.CreatedAt
        //    }).ToList();
        //}

        public async Task<Announcement?> GetAnnouncementById(int id)
        {
            var announcement = await _announcementRepository.GetAnnouncementById(id);
            if (announcement == null) return null;
            return new Announcement
            {
                Id = announcement.Id,
                Content = announcement.Content,
                ClassId = announcement.ClassId,
                UserId = announcement.UserId,
                CreatedAt = announcement.CreatedAt
            };
        }

        public async Task<Announcement> CreateAnnouncement(CreateAnnouncementDto dto)
        {
            if (string.IsNullOrWhiteSpace(dto.Content)) throw new ArgumentException("Content required");

            // Check if the class exists
            //var cls = await _announcementRepository.GetAnnouncementByClass(dto.ClassId);
            var cls = await _classRepository.GetAllClassesByTenantId(dto.UserId);
            if (cls == null) throw new KeyNotFoundException("Class not found");

            var announcement = new Announcement
            {
                Content = dto.Content,
                ClassId = dto.ClassId,
                UserId = dto.UserId,
                CreatedAt = DateTime.UtcNow
            };

            await _announcementRepository.CreateAnnouncement(announcement);

            return new Announcement
            {
                Id = announcement.Id,
                Content = announcement.Content,
                ClassId = announcement.ClassId,
                UserId = announcement.UserId,
                CreatedAt = announcement.CreatedAt
            };
        }

        //public AnnouncementService(AnnouncementRepository announcementRepository)
        //{
        //    _announcementRepository = announcementRepository;
        //}



        //public async Task<IEnumerable<AnnouncementDto>> GetAnnouncementsByClass(string classId)
        //{
        //    var announcements = _context.announcements.Where(a => a.ClassId == classId && !a.IsDeleted);
        //    return await Task.FromResult(announcements.Select(a => new AnnouncementDto
        //    {
        //        Id = a.Id,
        //        Content = a.Content,
        //        ClassId = a.ClassId,
        //        UserId = a.UserId,
        //        CreatedAt = a.CreatedAt
        //    }).ToList());
        //}
        //public async Task<AnnouncementDto?> GetAnnouncementById(int id)
        //{
        //    var announcement = await _context.announcements.FindAsync(id);
        //    if (announcement == null || announcement.IsDeleted) return null;
        //    return new AnnouncementDto
        //    {
        //        Id = announcement.Id,
        //        Content = announcement.Content,
        //        ClassId = announcement.ClassId,
        //        UserId = announcement.UserId,
        //        CreatedAt = announcement.CreatedAt
        //    };
        //}


        //public async Task<AnnouncementDto> CreateAnnouncement(CreateAnnouncementDto dto)
        //{
        //    if (string.IsNullOrWhiteSpace(dto.Content)) throw new ArgumentException("Content required");

        //    var cls = await _context.Set<Class>().FindAsync(dto.ClassId);
        //    if (cls == null) throw new KeyNotFoundException("Class not found");
        //    var announcement = new Announcement
        //    {
        //        Content = dto.Content,
        //        ClassId = dto.ClassId,
        //        UserId = dto.UserId,
        //        CreatedAt = DateTime.UtcNow
        //    };
        //    await _context.announcements.AddAsync(announcement);
        //    await _context.SaveChangesAsync();
        //    return new AnnouncementDto
        //    {
        //        Id = announcement.Id,
        //        Content = announcement.Content,
        //        ClassId = announcement.ClassId,
        //        UserId = announcement.UserId,
        //        CreatedAt = announcement.CreatedAt
        //    };
        //}
        public async Task DeleteAnnouncement(int AnnouncementId, string UserId)
        {
            var announcementTask = _announcementRepository.GetAnnouncementById(AnnouncementId);
            var announcement = await announcementTask; // Await the task to get the actual Announcement object
            if (announcement == null)
                throw new KeyNotFoundException("Announcement not found.");
            if (announcement.UserId != UserId)
            {
                throw new UnauthorizedAccessException("You are not authorized to delete this announcement.");
            }

            await _announcementRepository.DeleteAnnouncement(announcement);
        }

    }
}
