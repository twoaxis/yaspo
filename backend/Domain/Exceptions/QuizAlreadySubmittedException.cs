using System;

namespace Domain.Exceptions;

public class QuizAlreadySubmittedException : Exception
{
    public QuizAlreadySubmittedException() : base("You have already submitted this quiz.")
    {
    }

    public QuizAlreadySubmittedException(string message) : base(message)
    {
    }
}
