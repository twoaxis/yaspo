namespace Domain.Exceptions;

public class PlanLimitReachedException : Exception
{
    public PlanLimitReachedException() : base("Plan limit reached.") { }
    public PlanLimitReachedException(string message) : base(message) { }
}
