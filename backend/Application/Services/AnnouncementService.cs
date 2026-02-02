
using Application.DTOs.Announcements;
using Domain.Interfaces;
using Domain.Exceptions;

namespace Application.Services;

public class AnnouncementService(IAnnouncementRepository announcementRepository, IClassRepository classRepository, IFcmTokenRepository fcmRepository, INotificationProvider notificationProvider)
{
	private readonly IAnnouncementRepository _announcementRepository = announcementRepository;
	private readonly IClassRepository _classRepository = classRepository;
	private readonly IFcmTokenRepository _fcmRepository = fcmRepository;
	private readonly INotificationProvider _notificationProvider = notificationProvider;

	public async Task<string> CreateSingleClassAnnouncement(string tenantId, string content, string authorId, string authorName)
	{
		var uuid = Guid.NewGuid().ToString();
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);
	

		await _announcementRepository.CreateAnnouncement(uuid, classes[0].Id, content, authorId, DateTime.UtcNow);

		var tokens = await _fcmRepository.GetStudentsTokensByClassId(classes[0].Id);

		await _notificationProvider.SendNotifications(tokens, classes[0].Name, $"{authorName}: {content}");

		return uuid;
	}

	public async Task<List<AnnouncementDTO>> GetSingleClassAnnouncements(string tenantId)
	{
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);
		var announcements = await _announcementRepository.GetAnnouncementsByClassId(classes[0].Id);

		List<AnnouncementDTO> list = [];

		foreach (var announcement in announcements)
		{
			list.Add(new AnnouncementDTO()
			{
				Id = announcement.Id,
				Content = announcement.Content,
				AuthorName = announcement.Author.Name,
				CreatedAt = announcement.CreatedAt.ToUniversalTime()
			});
		}

		return list;
	}

	public async Task DeleteSingleClassAnnouncement(string tenantId, string announcementId)
	{
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);
		var announcement  = await _announcementRepository.GetAnnouncementById(announcementId) ?? throw new AnnouncementNotFoundException();
		
		if(announcement.ClassId != classes[0].Id)
		{
			throw new InvalidClassException();
		}
		
		await _announcementRepository.DeleteAnnouncement(announcementId);
	}
}
