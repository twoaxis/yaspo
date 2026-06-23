using System;

namespace Domain.Exceptions;

public class QuizNotActiveException : Exception
{
    public QuizNotActiveException() : base("The quiz is not currently active.")
    {
    }

    public QuizNotActiveException(string message) : base(message)
    {
    }
}
