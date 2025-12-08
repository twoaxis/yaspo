
namespace Domain.Entities
{
    public class Assignment
    {
        public string Id { get; set; }
        public string Title { get; set; }
        public string Description { get; set; }
        public DateTime CreatedAt { get; set; }
        public int MaxGrade { get; set; }
        public DateTime DueDate { get; set; }

        public string ClassId { get; set; }
        public Class Class { get; set; }

        public string AuthorId { get; set; }
        public User Author { get; set; }

        public Assignment() { }
        public Assignment(string title, string description, DateTime createdAt, int maxGrade, DateTime dueDate, string classId, string authorId)
        {
            Title = title;
            Description = description;
            CreatedAt = createdAt;
            MaxGrade = maxGrade;
            DueDate = dueDate;
            ClassId = classId;
            AuthorId = authorId;
        }

    }
}
