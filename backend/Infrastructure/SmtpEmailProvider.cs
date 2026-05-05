using Domain.Interfaces;
using System.Net;
using System.Net.Mail;

namespace Infrastructure;

public class SmtpEmailProvider(
	string host,
	int port,
	bool enableSsl,
	string? username,
	string? password,
	string fromEmail,
	string? fromName) : IEmailProvider
{
	private readonly string _host = host;
	private readonly int _port = port;
	private readonly bool _enableSsl = enableSsl;
	private readonly string? _username = username;
	private readonly string? _password = password;
	private readonly string _fromEmail = fromEmail;
	private readonly string? _fromName = fromName;

	public void SendEmail(string to, string subject, string body)
	{
		using var message = new MailMessage
		{
			From = string.IsNullOrWhiteSpace(_fromName)
				? new MailAddress(_fromEmail)
				: new MailAddress(_fromEmail, _fromName),
			Subject = subject,
			Body = body,
			IsBodyHtml = false
		};

		message.To.Add(new MailAddress(to));

		using var client = new SmtpClient(_host, _port)
		{
			EnableSsl = _enableSsl,
			DeliveryMethod = SmtpDeliveryMethod.Network,
			UseDefaultCredentials = false,
		};

		if (!string.IsNullOrWhiteSpace(_username))
		{
			client.Credentials = new NetworkCredential(_username, _password);
		}

		client.Send(message);
	}
}

