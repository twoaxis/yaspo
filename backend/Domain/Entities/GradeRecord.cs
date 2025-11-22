namespace Domain.Entities;

public class GradeRecord
{
	public string Id { get; private set; } = null!;
	public string GradeSheetId { get; set; } = null!;
	public GradeSheet GradeSheet{ get; set; } = null!;
	public string StudentId { get; set; } = null!;
	public User Student { get; set; } = null!;
	public string Grade { get; set; } = null!;

	public GradeRecord() { }

	public GradeRecord(string id, string gradeSheetId, string studentId, string grade)
	{
		Id = id;
		GradeSheetId = gradeSheetId;
		StudentId = studentId;
		Grade = grade;
	}
}
