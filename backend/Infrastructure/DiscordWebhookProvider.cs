using Domain.Interfaces;
using System.Net.Sockets;
using System.Text;
using System.Text.Json;

namespace Infrastructure;

public class DiscordWebhookProvider(string url): IEmailProvider
{
	private string Url => url;

	public async void SendEmail(string to, string subject, string body)
	{
		using var httpClient = new HttpClient();

		var payload = new
		{
			content = $"**To: {to}**\n\n# {subject}\n{body}"
		};

		var json = JsonSerializer.Serialize(payload);
		var content = new StringContent(json, Encoding.UTF8, "application/json");

		await httpClient.PostAsync(Url, content);
	}

    public void ConfirmEmail(string to, string token)
    {
        SendEmail(to, "Confirm your email", $"Please confirm your email by clicking the following link: https://example.com/confirm?token={token}");
    }

}
