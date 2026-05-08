namespace Domain.Exceptions;

public class PaymentFailedException : Exception
{
    public PaymentFailedException(string message = "Payment failed. Please check your card details.") : base(message) { }
}
