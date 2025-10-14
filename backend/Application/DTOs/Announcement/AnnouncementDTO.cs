namespace Application.DTOs.Announcement
{
    public class AnnouncementDto
    {
        public int Id { get; set; }
        public string Content { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime? UpdatedAt { get; set; }
        public string ClassId { get; set; }
        public string UserId { get; set; }
    }
}