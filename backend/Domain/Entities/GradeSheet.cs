namespace Domain.Entities;

public class GradeSheet
{
	public string Id { get; private set; } = null!;
	public string Name { get; private set; } = null!;
	public bool IsVisible { get; set; } = false;
	public string ClassId { get; set; } = null!;
	public Class Class { get; set; } = null!;
	public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
	public ICollection<GradeRecord> Grades { get; set; } = [];

	public GradeSheet() { }

	public GradeSheet(string id, string name, bool isVisible, string classId, DateTime createdAt, ICollection<GradeRecord> grades)
	{
		Id = id;
		Name = name;
		IsVisible = isVisible;
		ClassId = classId;
		CreatedAt = createdAt;
		Grades = grades;
	}

}
