using Domain.Interfaces;
using FirebaseAdmin;
using FirebaseAdmin.Messaging;
using Google.Apis.Auth.OAuth2;

namespace Infrastructure;

public class NotificationProvider : INotificationProvider
{
	public NotificationProvider(string serviceAccount) {

		if (FirebaseApp.DefaultInstance == null)
		{
			FirebaseApp.Create(new AppOptions
			{
				Credential = GoogleCredential.FromJson(serviceAccount)
			});
		}
	}

	public async Task SendNotifications(List<string> tokens, string title, string body)
	{
		const int batchSize = 500;
		for (int i = 0; i < tokens.Count; i += batchSize)
		{
			var batch = tokens.Skip(i).Take(batchSize).Select(token => new Message
			{
				Token = token,
				Notification = new Notification
				{
					Title = title,
					Body = body
				},
				Android = new AndroidConfig
				{
					Priority = Priority.High,
					Notification = new AndroidNotification
					{
						Priority = NotificationPriority.MAX,
					}
				},
			}).ToList();

			var response = await FirebaseMessaging.DefaultInstance.SendEachAsync(batch);

			//Console.WriteLine($"Batch {i / batchSize + 1}: {response.SuccessCount} success, {response.FailureCount} failed");

			// Optionally, handle failed tokens here and remove them from your table
		}
	}
}
