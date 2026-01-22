namespace Domain.Interfaces;
public interface INotificationProvider
{
	Task SendNotifications(List<string> tokens, string title, string body);
}
