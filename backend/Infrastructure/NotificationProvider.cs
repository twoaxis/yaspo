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
		var tasks = new List<Task<BatchResponse>>();

		foreach (var chunk in tokens.Chunk(batchSize))
		{
			var batch = chunk.Select(token => new Message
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

			tasks.Add(FirebaseMessaging.DefaultInstance.SendEachAsync(batch));
		}

		await Task.WhenAll(tasks);
	}
}
