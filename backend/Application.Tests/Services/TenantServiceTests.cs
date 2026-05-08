
using Application.Services;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;
using Moq;

namespace Application.Tests.Services;

public class TenantServiceTests
{
	private readonly Mock<ITenantRepository> _mockTenantRepository = new();
	private readonly Mock<IUserRepository> _mockUserRepository = new();
	private readonly Mock<IClassRepository> _mockClassRepository = new();
	private readonly Mock<IEmailProvider> _mockEmailProvider = new();

	private readonly TenantService _tenantService;

	public TenantServiceTests()
	{
		_tenantService = new TenantService(
			_mockTenantRepository.Object,
			_mockUserRepository.Object,
			_mockClassRepository.Object,
			_mockEmailProvider.Object
		);
	}

	[Fact]
	public async Task CreateSingleClassTenant_Success()
	{
		string testUuid = "test-uuid";
		string testName = "test name";
		string testPlan = "BASIC";
		_mockUserRepository.Setup(r => r.GetUserById(testUuid)).ReturnsAsync(new User { Email = "test@test.com" });

		await _tenantService.CreateSingleClassTenant(testUuid, testName, testPlan, "1234123412341234", "06/2026", "123", "Mohamed Eldahtoury");

		_mockTenantRepository.Verify(r => r.CreateTenant(
			It.IsAny<string>(),
			testName,
			TenantType.SINGLE_CLASS,
			SubscriptionPlan.BASIC,
			"ACTIVE",
			It.IsAny<DateTime>(),
			"Visa",
			"1234",
			"06/2026",
			"Mohamed Eldahtoury"), 
			Times.Once);

		_mockClassRepository.Verify(r => r.CreateClass(
			It.IsAny<string>(),
			testName,
			It.IsAny<string>()),
			Times.Once);

		_mockUserRepository.Verify(r => r.SetUserTenant(
			testUuid, It.IsAny<string>()),
			Times.Once);
	}

	[Fact]
	public async Task CreateOrganizationTenant_Success()
	{
		string testUuid = "test-uuid";
		string testName = "test name";
		string testPlan = "STARTER";
		_mockUserRepository.Setup(r => r.GetUserById(testUuid)).ReturnsAsync(new User { Email = "test@test.com" });

		await _tenantService.CreateOrganizationTenant(testUuid, testName, testPlan, "1234123412341234", "06/2026", "123", "Mohamed Eldahtoury");

		_mockTenantRepository.Verify(r => r.CreateTenant(
			It.IsAny<string>(),
			testName,
			TenantType.ORGANIZATION,
			SubscriptionPlan.STARTER,
			"ACTIVE",
			It.IsAny<DateTime>(),
			"Visa",
			"1234",
			"06/2026",
			"Mohamed Eldahtoury"),
			Times.Once);

		_mockUserRepository.Verify(r => r.SetUserTenant(
			testUuid, It.IsAny<string>()),
			Times.Once);
	}

	[Fact]
	public async Task DeleteTenant_ShouldThrowAnExceptionWhenUserNotFound()
	{
		string testUuid = "test-uuid";
		string testTenantId = "test-tenant";

		_mockUserRepository.Setup(r => r.GetUserById(testUuid))
					 .ReturnsAsync((User?)null);

		await Assert.ThrowsAsync<UserNotFoundException>(
			() => _tenantService.DeleteTenant(testUuid, testTenantId, "any_password"));
	}

	[Fact]
	public async Task DeleteTenant_ShouldThrowAnExceptionWhenTenantNotFound()
	{
		string testEmail = "test@example.com";
		string testUuid = "test-uuid";
		string testTenantId = "test-tenant";

		_mockUserRepository.Setup(r => r.GetUserById(testUuid))
			.ReturnsAsync(new User("id", "Existing User", testEmail, "hashedpassword", UserType.STAFF, null, DateTime.UtcNow, []));

		_mockTenantRepository.Setup(r => r.GetTenantById(testTenantId))
			.ReturnsAsync((Tenant?) null);

		await Assert.ThrowsAsync<TenantNotFoundException>(
			() => _tenantService.DeleteTenant(testUuid, testTenantId, "any_password"));
	}

	[Fact]
	public async Task DeleteTenant_ShouldThrowAnExceptionWhenIncorrectPassword()
	{
		string testEmail = "test@example.com";
		string testUuid = "test-uuid";
		string testTenantId = "test-tenant";
		string hashedPassword = BCrypt.Net.BCrypt.HashPassword("test_password");

		_mockUserRepository.Setup(r => r.GetUserById(testUuid))
			.ReturnsAsync(new User("id", "Existing User", testEmail, hashedPassword, UserType.STAFF, null, DateTime.UtcNow, []));

		_mockTenantRepository.Setup(r => r.GetTenantById(testTenantId))
			.ReturnsAsync(new Tenant(testTenantId, "Math", TenantType.SINGLE_CLASS, SubscriptionPlan.BASIC, "ACTIVE", DateTime.UtcNow.AddMonths(1)));

		await Assert.ThrowsAsync<InvalidCredentialsException>(
			() => _tenantService.DeleteTenant(testUuid, testTenantId, "any_password"));
	}

	[Fact]
	public async Task DeleteTenant_Success()
	{
		string testEmail = "test@example.com";
		string testUuid = "test-uuid";
		string testTenantId = "test-tenant";
		string hashedPassword = BCrypt.Net.BCrypt.HashPassword("test_password");

		_mockUserRepository.Setup(r => r.GetUserById(testUuid))
			.ReturnsAsync(new User("id", "Existing User", testEmail, hashedPassword, UserType.STAFF, null, DateTime.UtcNow, []));

		_mockTenantRepository.Setup(r => r.GetTenantById(testTenantId))
			.ReturnsAsync(new Tenant(testTenantId, "Math", TenantType.SINGLE_CLASS, SubscriptionPlan.BASIC, "ACTIVE", DateTime.UtcNow.AddMonths(1)));

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class("class_id", "class name", testTenantId)
		]);

		await _tenantService.DeleteTenant(testUuid, testTenantId, "test_password");

		_mockClassRepository.Verify(r => r.DeleteClassesByTenantId(testTenantId), Times.Once);
		_mockUserRepository.Verify(r => r.DeleteUsersByTenantId(testTenantId), Times.Once);
		_mockTenantRepository.Verify(r => r.DeleteTenant(testTenantId), Times.Once);
	}

	[Fact]
	public async Task DeleteOrganizationTenant_Success()
	{
		string testEmail = "test@example.com";
		string testUuid = "test-uuid";
		string testTenantId = "test-tenant-org";
		string hashedPassword = BCrypt.Net.BCrypt.HashPassword("test_password");

		_mockUserRepository.Setup(r => r.GetUserById(testUuid))
			.ReturnsAsync(new User("id", "Existing User", testEmail, hashedPassword, UserType.STAFF, null, DateTime.UtcNow, []));

		_mockTenantRepository.Setup(r => r.GetTenantById(testTenantId))
			.ReturnsAsync(new Tenant(testTenantId, "OrgName", TenantType.ORGANIZATION, SubscriptionPlan.STARTER, "ACTIVE", DateTime.UtcNow.AddMonths(1)));

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class("class_id_1", "class name 1", testTenantId),
			new Class("class_id_2", "class name 2", testTenantId)
		]);

		await _tenantService.DeleteTenant(testUuid, testTenantId, "test_password");

		_mockUserRepository.Verify(r => r.RemoveUserFromClass(testUuid, "class_id_1"), Times.Once);
		_mockUserRepository.Verify(r => r.RemoveUserFromClass(testUuid, "class_id_2"), Times.Once);

		_mockClassRepository.Verify(r => r.DeleteClassesByTenantId(testTenantId), Times.Once);
		_mockUserRepository.Verify(r => r.DeleteUsersByTenantId(testTenantId), Times.Once);
		_mockTenantRepository.Verify(r => r.DeleteTenant(testTenantId), Times.Once);
	}
}
