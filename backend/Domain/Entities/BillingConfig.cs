namespace Domain.Entities;

public class BillingPlanConfig
{
    public int MaxStaff { get; set; }
    public int MaxStudents { get; set; }
    public bool AllowAIQuiz { get; set; }
}

public class BillingConfig
{
    public Dictionary<string, BillingPlanConfig> BillingPlans { get; set; } = new();
}
