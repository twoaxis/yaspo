using System.Net;
using System.Net.Mail;
using Domain.Interfaces;

namespace Infrastructure;

public class GmailSmtpProvider(string fromAddress, string username, string password) : IEmailProvider
{
    public void SendEmail(string to, string subject, string body)
    {
        try
        {
            using var client = new SmtpClient("smtp.gmail.com", 587)
            {
                Credentials = new NetworkCredential(username, password),
                EnableSsl = true
            };

            var mailMessage = new MailMessage
            {
                From = new MailAddress(fromAddress),
                Subject = subject,
                Body = body,
                IsBodyHtml = false,
            };
            mailMessage.To.Add(to);

            client.Send(mailMessage);
        }
        catch (Exception ex)
        {
            // Log exception or handle it, for now we will just write to console
            Console.WriteLine($"Failed to send email to {to}: {ex.Message}");
        }
    }
}
