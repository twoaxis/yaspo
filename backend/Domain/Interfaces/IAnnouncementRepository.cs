using Domain.Entities;

namespace Domain.Interfaces;

public interface IAnnouncementRepository
{
	Task<List<Announcement>> GetAnnouncementsByClassId(string classId);
	Task<Announcement?> GetAnnouncementById(string announcementId);
	Task CreateAnnouncement(string announcementId, string classId, string content, string authorId, DateTime createdAt);
	Task DeleteAnnouncement(string id);
}
