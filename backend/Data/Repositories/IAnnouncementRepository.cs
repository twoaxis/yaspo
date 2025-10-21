using Domain.Entities;

namespace Data.Repositories
{
    public interface IAnnouncementRepository
    {
        //Task<IEnumerable<Announcement>> GetAnnouncementByClass(string ClassId);
        Task<Announcement> GetAnnouncementById(int id);
        Task CreateAnnouncement(Announcement announcement);
        Task DeleteAnnouncement(Announcement announcement);
    }
}
