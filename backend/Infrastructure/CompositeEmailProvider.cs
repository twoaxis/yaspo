using Domain.Interfaces;

namespace Infrastructure;

public class CompositeEmailProvider(IEnumerable<IEmailProvider> providers) : IEmailProvider
{
    public void SendEmail(string to, string subject, string body)
    {
        foreach (var provider in providers)
        {
            try
            {
                provider.SendEmail(to, subject, body);
            }
            catch (Exception ex)
            {
                // Ensure one failure doesn't stop others
                Console.WriteLine($"Provider {provider.GetType().Name} failed to send email: {ex.Message}");
            }
        }
    }
}
