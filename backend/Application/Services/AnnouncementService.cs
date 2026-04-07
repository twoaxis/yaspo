
using Application.DTOs.Announcements;
using Domain.Interfaces;
using Domain.Exceptions;
using Application.DTOs.Tenant;

namespace Application.Services;

public class AnnouncementService(IAnnouncementRepository announcementRepository, IClassRepository classRepository, IFcmTokenRepository fcmRepository, INotificationProvider notificationProvider, IUserRepository userRepository) : BaseClassService(classRepository, userRepository)
{
	private readonly IAnnouncementRepository _announcementRepository = announcementRepository;

	private readonly IFcmTokenRepository _fcmRepository = fcmRepository;
	private readonly INotificationProvider _notificationProvider = notificationProvider;

	public async Task<string> CreateSingleClassAnnouncement(TokenTenantDTO tenant, string classId, string content, string authorId, string authorName)
	{
		var resolvedClassId = await ResolveClassId(tenant, classId);
		await ValidateUserInClass(authorId, Domain.Enums.UserType.STAFF, resolvedClassId);

		var uuid = Guid.NewGuid().ToString();

		await _announcementRepository.CreateAnnouncement(uuid, resolvedClassId, content, authorId, DateTime.UtcNow);

		var tokens = await _fcmRepository.GetStudentsTokensByClassId(resolvedClassId);

        var _class = await _classRepository.GetClassById(resolvedClassId, tenant.Id);
		await _notificationProvider.SendNotifications(tokens, _class!.Name, $"{authorName}: {content}");

		return uuid;
	}

	public async Task<List<AnnouncementDTO>> GetSingleClassAnnouncements(TokenTenantDTO tenant, string classId, Domain.Enums.UserType userType, string userId)
	{
		var resolvedClassId = await ResolveClassId(tenant, classId);
		await ValidateUserInClass(userId, userType, resolvedClassId);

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

	public async Task DeleteSingleClassAnnouncement(TokenTenantDTO tenant, string classId, string announcementId, string userId)
	{
		var resolvedClassId = await ResolveClassId(tenant, classId);
		await ValidateUserInClass(userId, Domain.Enums.UserType.STAFF, resolvedClassId);

		var announcement  = await _announcementRepository.GetAnnouncementById(announcementId) ?? throw new AnnouncementNotFoundException();
		
		if(announcement.ClassId != resolvedClassId)
		{
			throw new InvalidClassException();
		}
		
		await _announcementRepository.DeleteAnnouncement(announcementId);
	}
}
