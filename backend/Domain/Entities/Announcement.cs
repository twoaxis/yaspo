namespace Domain.Entities;

public class Announcement
{
	public string Id { get; set; } = null!;
	public string Content { get; set; } = null!;

	public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

	public string ClassId { get; set; } = null!;
	public Class Class { get; set; } = null!;

	public string AuthorId { get; set; } = null!;
	public User Author { get; set; } = null!;

	public Announcement() { }

	public Announcement(string id, string content, string classId, string authorId, DateTime createdAt)
	{
		Id = id;
		Content = content;
		ClassId = classId;
		AuthorId = authorId;
		CreatedAt = createdAt;
	}

}
