
using Application.DTOs.Announcements;
using Application.DTOs.Tenant;
using Domain.Entities;
using Domain.Exceptions;
using Domain.Interfaces;

namespace Application.Services;

public class AnnouncementService(IAnnouncementRepository announcementRepository, IUserRepository userRepository, IClassRepository classRepository, IFcmTokenRepository fcmRepository, INotificationProvider notificationProvider) : BaseClassService(classRepository, userRepository)
{
	private readonly IAnnouncementRepository _announcementRepository = announcementRepository;
	private readonly IFcmTokenRepository _fcmRepository = fcmRepository;
	private readonly INotificationProvider _notificationProvider = notificationProvider;

	public async Task<string> CreateAnnouncement(TokenTenantDTO tenant, string classId,  string content, string authorId, string authorName)
	{
		var uuid = Guid.NewGuid().ToString();
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, authorId);

		await _announcementRepository.CreateAnnouncement(uuid, resolvedClassId, content, authorId, DateTime.UtcNow);

		var tokens = await _fcmRepository.GetStudentsTokensByClassId(resolvedClassId);

        var _class = await _classRepository.GetClassById(resolvedClassId, tenant.Id);
		await _notificationProvider.SendNotifications(tokens, _class!.Name, $"{authorName}: {content}");

		return uuid;
	}

	public async Task<List<AnnouncementDTO>> GetAnnouncements(TokenTenantDTO tenant, string classId, string authorId)
	{
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, authorId);
		var announcements = await _announcementRepository.GetAnnouncementsByClassId(resolvedClassId);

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

	public async Task DeleteAnnouncement(TokenTenantDTO tenant, string classId, string announcementId, string userId)
	{
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);
		var announcement  = await _announcementRepository.GetAnnouncementById(announcementId) ?? throw new AnnouncementNotFoundException();
		
		if(announcement.ClassId != resolvedClassId)
		{
			throw new InvalidClassException();
		}
		
		await _announcementRepository.DeleteAnnouncement(announcementId);
	}
}
