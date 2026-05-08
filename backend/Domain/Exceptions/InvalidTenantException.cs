namespace Domain.Exceptions;

public class InvalidTenantException : Exception
{
    public InvalidTenantException(string message = "Invalid tenant.") : base(message) { }
}
