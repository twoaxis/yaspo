using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using Domain.Enums;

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
    public AiGradingMode AiGradingMode { get; set; } = AiGradingMode.None;
    public string ClassId { get; set; } = null!;
    public Class Class { get; set; } = null!;
    public ICollection<Question> Questions { get; set; } = [];
	[NotMapped]
	public int TotalPoints => Questions.Sum(q => q.Points);
	public Quiz() { }

    public Quiz(string id, string title, bool isPublished, string educatorId, DateTime createdAt, DateTime startsAt, DateTime endsAt, int timeLimitInMinutes, AiGradingMode aiGradingMode, string classId,ICollection<Question> questions)
    {
        Id = id;
        Title = title;
        IsPublished = isPublished;
        EducatorId = educatorId;
        CreatedAt = createdAt;
		StartsAt = startsAt;
		EndsAt = endsAt;
		TimeLimitInMinutes = timeLimitInMinutes;
        AiGradingMode = aiGradingMode;
        ClassId = classId;
        Questions = questions;
    }






}
