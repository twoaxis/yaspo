namespace Domain.Exceptions;

public class InvalidQuizException : Exception
{
	public InvalidQuizException()
	{
	}

	public InvalidQuizException(string message) : base(message)
	{
	}
}

