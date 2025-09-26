using Application.Services;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;
using Moq;
using System;

namespace Application.Tests.Services;

public class AuthServiceTests
{
    [Fact]
	public async Task Signup_ShouldReturnTokensOnSuccess()
	{
		var mockUserRepo = new Mock<IUserRepository>();
		var mockRefreshTokenRepo = new Mock<IRefreshTokenRepository>();
		var mockJwtProvider = new Mock<IUserJwtProvider>();

		string testEmail = "test@twoaxis.org";
		string testName = "Test User";
		string testPassword = "password123";
		string testUuid = "test-uuid";
		List<Permission> testPermissions =
		[
			new() { Type = PermissionType.MANAGE_SELF_PROFILE, UserId = testUuid },
			new() { Type = PermissionType.MANAGE_STUDENTS, UserId = testUuid },
			new() { Type = PermissionType.MANAGE_STAFF, UserId = testUuid },
			new() { Type = PermissionType.MANAGE_BILLING, UserId = testUuid },
			new() { Type = PermissionType.MANAGE_TENANT, UserId = testUuid },
			new() { Type = PermissionType.EDUCATOR, UserId = testUuid },
		];

		mockUserRepo.Setup(r => r.GetUserByEmail(testEmail)).ReturnsAsync((User?) null);

		mockJwtProvider
			.Setup(p => p.CreateToken(It.IsAny<string>(), It.IsAny<string>(), It.IsAny<string>(), null, UserType.STAFF, It.IsAny<IEnumerable<Permission>>()))
			.Returns("dummy.jwt.token");

		var authService = new AuthService(mockUserRepo.Object, mockRefreshTokenRepo.Object, mockJwtProvider.Object);

		var result = await authService.Signup(testName, testEmail, testPassword);

		Assert.NotNull(result);
		Assert.Equal("dummy.jwt.token", result.AccessToken);
		Assert.NotNull(result.RefreshToken);

		mockUserRepo.Verify(r => r.CreateUser(
			It.IsAny<string>(),
			testName,
			testEmail,
			It.IsAny<string>(),
			UserType.STAFF,
			null,
			It.Is<ICollection<Permission>>(perms =>
				perms.Count == testPermissions.Count &&
				testPermissions.All(ep => perms.Any(p => p.Type == ep.Type))
			)),
			Times.Once);

		mockRefreshTokenRepo.Verify(r => r.AddToken(
			It.IsAny<string>(),
			It.IsAny<string>(),
			It.IsAny<DateTime>()),
			Times.Once);
	}

	[Fact]
	public async Task Signup_ShouldThrowExceptionIfUserExists()
	{
		var mockUserRepo = new Mock<IUserRepository>();
		var mockRefreshTokenRepo = new Mock<IRefreshTokenRepository>();
		var mockJwtProvider = new Mock<IUserJwtProvider>();

		string testEmail = "existing@twoaxis.org";

		mockUserRepo.Setup(r => r.GetUserByEmail(testEmail))
			.ReturnsAsync(new User("id", "Existing User", testEmail, "hashedpassword", UserType.STAFF, null, []));

		var authService = new AuthService(mockUserRepo.Object, mockRefreshTokenRepo.Object, mockJwtProvider.Object);

		await Assert.ThrowsAsync<UserExistsException>(() => authService.Signup("Test", testEmail, "password123"));
		
		mockUserRepo.Verify(r => r.CreateUser(It.IsAny<string>(), It.IsAny<string>(), It.IsAny<string>(), It.IsAny<string>(), It.IsAny<UserType>(), It.IsAny<string?>(), It.IsAny<ICollection<Permission>>()), Times.Never);
		mockRefreshTokenRepo.Verify(r => r.AddToken(It.IsAny<string>(), It.IsAny<string>(), It.IsAny<DateTime>()), Times.Never);
	}
}
