using System.ComponentModel.DataAnnotations;

namespace Domain.Entities
{
    public class Announcement
    {
       public int Id { get; set; }
        public string Content { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime UpdatedAt { get; set; }
        public string UserId { get; set; }
        public string ClassId { get; set; }
        public User User { get; set; }
        public Class Class { get; set; }
    }
}