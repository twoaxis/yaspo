using System;

namespace Domain.Exceptions;

public class AIServiceUnavailableException : Exception
{
    public AIServiceUnavailableException(string message) : base(message)
    {
    }
}
