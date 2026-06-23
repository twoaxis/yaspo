using System.Collections.Generic;

namespace Application.DTOs.Quiz;

public class GradeSubmissionDto
{
    public Dictionary<string, int> Grades { get; set; } = new();
}
