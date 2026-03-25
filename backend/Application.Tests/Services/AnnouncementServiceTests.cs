using Application.DTOs.Announcements;
using Application.Services;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Application.DTOs.Tenant;
using Domain.Interfaces;
using Moq;
using System.Runtime.InteropServices.Marshalling;
using Xunit.Sdk;

namespace Application.Tests.Services;

public class AnnouncementServiceTests
{
	private readonly Mock<IClassRepository> _mockClassRepository = new();
	private readonly Mock<IAnnouncementRepository> _mockAnnouncementRepository = new();
	private readonly Mock<IFcmTokenRepository> _mockFcmTokenRepository = new();
	private readonly Mock<INotificationProvider> _mockNotificationProvider = new();

	private readonly AnnouncementService _announcementService;

	public AnnouncementServiceTests()
	{
		_announcementService = new AnnouncementService(
			_mockAnnouncementRepository.Object,
			_mockClassRepository.Object,
			_mockFcmTokenRepository.Object, 
			_mockNotificationProvider.Object
		);
	}

	[Fact]
	public async Task CreateSingleClassAnnouncement_Success()
	{
		string testTenantId = "Test Tenant ID";
		string testClassId = "Test Class ID";
		string testClassName = "Test Class Name";
		string testContent = "Test Announcement";
		string testAuthorId = "Test Author ID";
		string testAuthorName = "Test Author Name";

        _mockClassRepository.Setup(r => r.GetClassById(testClassId, testTenantId)).ReturnsAsync(new Class(testClassId, testClassName, testTenantId));
		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
			]);

		string uuid = await _announcementService.CreateSingleClassAnnouncement(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testContent, testAuthorId, testAuthorName);

		_mockClassRepository.Verify(r => r.GetAllClassesByTenantId(testTenantId), Times.Once);

		_mockAnnouncementRepository.Verify(r => r.CreateAnnouncement(
			It.IsAny<string>(),
			testClassId,
			testContent,
			testAuthorId,
			It.Is<DateTime>(d => (DateTime.UtcNow - d).TotalSeconds < 5) // Grace period.
			), Times.Once);

		Assert.NotNull(uuid);
		Assert.IsType<string>(uuid);
	}

	[Fact]
	public async Task GetSingleClassAnnouncements_Success()
	{
		string testTenantId = "Test Tenant ID";
		string testClassId = "Test Class ID";
		string testClassName = "Test Class Name";
		string testContent = "Test Announcement";
		string testAuthorId = "Test Author ID";

		var mockAnnouncements = new List<Announcement>
		{
			new("test announcement ID", testContent, testClassId, testAuthorId, DateTime.UtcNow) { Author = new("id1", "Existing User 1","test1@example.com", "hashedpassword", UserType.STAFF, null, DateTime.UtcNow, []) },
			new("test announcement ID", testContent, testClassId, testAuthorId, DateTime.UtcNow) { Author = new("id1", "Existing User 1","test1@example.com", "hashedpassword", UserType.STAFF, null, DateTime.UtcNow, []) },
			new("test announcement ID", testContent, testClassId, testAuthorId, DateTime.UtcNow) { Author = new("id1", "Existing User 1", "test1@example.com", "hashedpassword", UserType.STAFF, null, DateTime.UtcNow, []) }
		};

        _mockClassRepository.Setup(r => r.GetClassById(testClassId, testTenantId)).ReturnsAsync(new Class(testClassId, testClassName, testTenantId));
		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testContent)
			]);

		_mockAnnouncementRepository.Setup(r => r.GetAnnouncementsByClassId(testClassId)).ReturnsAsync(mockAnnouncements);

		var announcements = await _announcementService.GetSingleClassAnnouncements(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single");

		_mockClassRepository.Verify(r => r.GetAllClassesByTenantId(testTenantId), Times.Once);
		_mockAnnouncementRepository.Verify(r => r.GetAnnouncementsByClassId(testClassId), Times.Once);

		Assert.NotNull(announcements);
		Assert.IsType<List<AnnouncementDTO>>(announcements);
	}

	[Fact]
	public async Task DeleteSingleClassAnnouncement_ShouldThrowExceptionIfClassMismatch()
	{
		string testTenantId = "Test Tenant ID";
		string testAnnouncementId = "Test Announcement ID";
		string testClassId = "Test Class ID";
		string testClassName = "Test Class Name";
		string testContent = "Test Announcement";

        _mockClassRepository.Setup(r => r.GetClassById(testClassId, testTenantId)).ReturnsAsync(new Class(testClassId, testClassName, testTenantId));
		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
			]);

		_mockAnnouncementRepository.Setup(r => r.GetAnnouncementById(testAnnouncementId)).ReturnsAsync(
			new Announcement(testAnnouncementId, testContent, "Different Class Id", "", DateTime.UtcNow)
			);

		await Assert.ThrowsAsync<InvalidClassException>(() => _announcementService.DeleteSingleClassAnnouncement(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testAnnouncementId));

	}

	[Fact]
	public async Task DeleteSingleClassAnnouncement_Success()
	{
		string testTenantId = "Test Tenant ID";
		string testAnnouncementId = "Test Announcement ID";
		string testClassId = "Test Class ID";
		string testClassName = "Test Class Name";
		string testContent = "Test Announcement";

        _mockClassRepository.Setup(r => r.GetClassById(testClassId, testTenantId)).ReturnsAsync(new Class(testClassId, testClassName, testTenantId));
		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
			]);

		_mockAnnouncementRepository.Setup(r => r.GetAnnouncementById(testAnnouncementId)).ReturnsAsync(
			new Announcement(testAnnouncementId, testContent, testClassId, "", DateTime.UtcNow)
			);

		await _announcementService.DeleteSingleClassAnnouncement(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testAnnouncementId);

		_mockAnnouncementRepository.Verify(r => r.DeleteAnnouncement(testAnnouncementId), Times.Once);

	}
}
