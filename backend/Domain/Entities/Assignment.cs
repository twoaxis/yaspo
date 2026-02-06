using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace Domain.Entities;

public class Assignment
{
    public string Id { get; set; } = null!;
    public string Title { get; set; } = null!;
    public string Description { get; set; } = null!;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public int MaxGrade { get; set; } = 0;
    public DateTime DueDate { get; set; } = DateTime.UtcNow;

    public string ClassId { get; set; } = null!;
    public Class Class { get; set; } = null!;

    public string AuthorId { get; set; } = null!;
    public User Author { get; set; } = null!;
	public bool IsVisible { get; set; } = false;

	public Assignment() { }
    public Assignment(string title, string description, DateTime createdAt, int maxGrade, DateTime dueDate, string classId, string authorId, bool isVisible)
    {
        Title = title;
        Description = description;
        CreatedAt = createdAt;
        MaxGrade = maxGrade;
        DueDate = dueDate;
        ClassId = classId;
        AuthorId = authorId;
		IsVisible = isVisible;
    }

}
