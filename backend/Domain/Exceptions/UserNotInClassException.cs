namespace Domain.Exceptions;

public class UserNotInClassException : Exception
{
    public UserNotInClassException() : base("User is not assigned to this class.")
    {
    }

    public UserNotInClassException(string message) : base(message)
    {
    }

    public UserNotInClassException(string message, Exception inner) : base(message, inner)
    {
    }
}
