using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Domain.Entities;

public class Quiz
{
    public string Id { get;  set; } = null!;
    public string Title { get; set; } = null!;
    public bool IsPublished { get; set; } = false;
    public string EducatorId { get; set; } = null!;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
	public DateTime StartsAt { get; set; } 
	public DateTime EndsAt { get; set; } 
    public int TimeLimitInMinutes { get; set; } = 0;
    public string ClassId { get; set; } = null!;
    public Class Class { get; set; } = null!;
    public ICollection<Question> Questions { get; set; } = [];
    public bool AutoGrade { get; set; } = false;
    public bool ShowMarksAtEnd { get; set; } = true;
	[NotMapped]
	public int TotalPoints => Questions.Sum(q => q.Points);
	public Quiz() { }

    public Quiz(string id, string title, bool isPublished, string educatorId, DateTime createdAt, DateTime startsAt, DateTime endsAt, int timeLimitInMinutes, string classId, ICollection<Question> questions, bool autoGrade = false, bool showMarksAtEnd = true)
    {
        Id = id;
        Title = title;
        IsPublished = isPublished;
        EducatorId = educatorId;
        CreatedAt = createdAt;
		StartsAt = startsAt;
		EndsAt = endsAt;
		TimeLimitInMinutes = timeLimitInMinutes;
        ClassId = classId;
        Questions = questions;
        AutoGrade = autoGrade;
        ShowMarksAtEnd = showMarksAtEnd;
    }






}
