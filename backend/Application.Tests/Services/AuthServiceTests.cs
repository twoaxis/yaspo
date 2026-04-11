using Application.Services;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;
using Moq;

namespace Application.Tests.Services;

public class AuthServiceTests
{
	private readonly Mock<IUserRepository> _mockUserRepo = new();
	private readonly Mock<IRefreshTokenRepository> _mockRefreshRepo = new();
	private readonly Mock<IUserJwtProvider> _mockJwtProvider = new();
	private readonly Mock<IFcmTokenRepository> _mockFcmTokenRepo = new();
	private readonly Mock<IPasswordResetTokenRepository> _mockPasswordResetTokenRepo = new();
	private readonly Mock<IEmailProvider> _mockEmailProvider = new();

	private readonly AuthService _authService;

	public AuthServiceTests()
	{
		_authService = new AuthService(
			_mockUserRepo.Object,
			_mockRefreshRepo.Object,
			_mockFcmTokenRepo.Object,
			_mockJwtProvider.Object,
			_mockPasswordResetTokenRepo.Object,
			_mockEmailProvider.Object
		);
	}

	[Fact]
	public async Task Signup_ShouldReturnTokensOnSuccess()
	{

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

		_mockUserRepo.Setup(r => r.GetUserByEmail(testEmail)).ReturnsAsync((User?) null);

		_mockJwtProvider
			.Setup(p => p.CreateToken(It.IsAny<string>(), It.IsAny<string>(), It.IsAny<string>(), null, UserType.STAFF, It.IsAny<IEnumerable<Permission>>()))
			.Returns("dummy.jwt.token");

		var result = await _authService.Signup(testName, testEmail, testPassword, null);

		Assert.NotNull(result);
		Assert.Equal("dummy.jwt.token", result.AccessToken);
		Assert.NotNull(result.RefreshToken);

		_mockUserRepo.Verify(r => r.CreateUser(
			It.IsAny<string>(),
			testName,
			testEmail,
			It.IsAny<string>(),
			UserType.STAFF,
			null, 
			It.Is<DateTime>(d => (DateTime.UtcNow - d).TotalSeconds < 5), // Grace period
			It.Is<ICollection<Permission>>(perms =>
				perms.Count == testPermissions.Count &&
				testPermissions.All(ep => perms.Any(p => p.Type == ep.Type))
			)),
			Times.Once);

		_mockRefreshRepo.Verify(r => r.AddToken(
			It.IsAny<string>(),
			It.IsAny<string>(),
			It.IsAny<DateTime>()),
			Times.Once);
	}

	[Fact]
	public async Task Signup_ShouldThrowExceptionIfUserExists()
	{
		string testEmail = "existing@twoaxis.org";

		_mockUserRepo.Setup(r => r.GetUserByEmail(testEmail))
			.ReturnsAsync(new User("id", "Existing User", testEmail, "hashedpassword", UserType.STAFF, null, DateTime.UtcNow, []));

		await Assert.ThrowsAsync<UserExistsException>(() => _authService.Signup("Test", testEmail, "password123", null));

		_mockUserRepo.Verify(r => r.CreateUser(It.IsAny<string>(), It.IsAny<string>(), It.IsAny<string>(), It.IsAny<string>(), It.IsAny<UserType>(), It.IsAny<string?>(), It.IsAny<DateTime>(), It.IsAny<ICollection<Permission>>()), Times.Never);
		_mockRefreshRepo.Verify(r => r.AddToken(It.IsAny<string>(), It.IsAny<string>(), It.IsAny<DateTime>()), Times.Never);
	}

	[Fact]
	public async Task Login_Successful()
	{
		var email = "test@twoaxis.org";
		var password = "password";
		var hashedPassword = BCrypt.Net.BCrypt.HashPassword(password);

		var user = new User(
			id: Guid.NewGuid().ToString(),
			name: "Test User",
			email: email,
			password: hashedPassword,
			type: UserType.STAFF,
			tenantId: null,
			createdAt: DateTime.UtcNow,
			permissions: []
		);

		_mockUserRepo.Setup(r => r.GetUserByEmail(email))
					 .ReturnsAsync(user);

		_mockJwtProvider.Setup(j => j.CreateToken(
				user.Id, user.Name, user.Email, user.Tenant, user.Type, user.Permissions))
			.Returns("jwt_token");

		var result = await _authService.Login(email, password, null);

		Assert.NotNull(result);
		Assert.Equal("jwt_token", result.AccessToken);
		Assert.NotNull(result.RefreshToken);

		_mockRefreshRepo.Verify(r => r.AddToken(
			It.IsAny<string>(), user.Id, It.IsAny<DateTime>()), Times.Once);
	}

	[Fact]
	public async Task Login_ShouldThrowAnExceptionWhenUserNotFound()
	{
		var email = "test@twoaxis.org";
		_mockUserRepo.Setup(r => r.GetUserByEmail(email))
					 .ReturnsAsync((User?)null);

		await Assert.ThrowsAsync<InvalidCredentialsException>(
			() => _authService.Login(email, "any_password", null));
	}

	[Fact]
	public async Task Login_ShouldThrowAnExceptionWhenIncorrectPassword()
	{
		var email = "test@twoaxis.org";
		var user = new User(
			id: Guid.NewGuid().ToString(),
			name: "Test User",
            email: email,
			password: BCrypt.Net.BCrypt.HashPassword("correct_password"),
			type: UserType.STAFF,
			tenantId: null,
			createdAt: DateTime.UtcNow,
			permissions: []
		);

		_mockUserRepo.Setup(r => r.GetUserByEmail(email))
					 .ReturnsAsync(user);

		await Assert.ThrowsAsync<InvalidCredentialsException>(
			() => _authService.Login(email, "wrong_password", null));
	}

	[Fact]
	public async Task Logout_ShouldThrowAnExceptionWhenRefreshTokenNotFound()
	{
		var refreshToken = "test_refresh_token";
		var user = new User(
			id: "test_id",
			name: "Test User",
			email: "test@twoaxis.org",
			password: "",
			type: UserType.STAFF,
			tenantId: null,
			createdAt: DateTime.UtcNow,
			permissions: []
		);

		_mockRefreshRepo.Setup(r => r.GetToken(refreshToken))
					 .ReturnsAsync((RefreshToken?) null);

		await Assert.ThrowsAsync<InvalidRefreshTokenException>(
			() => _authService.Logout("test_id", refreshToken, null));

		_mockRefreshRepo.Verify(r => r.GetToken(refreshToken), Times.Once);
		_mockRefreshRepo.Verify(r => r.DeleteToken(refreshToken), Times.Never);
		_mockFcmTokenRepo.Verify(r => r.DeleteToken(It.IsAny<string>()), Times.Never);
	}
	[Fact]
	public async Task Logout_ShouldThrowAnExceptionWhenInvalidRefreshToken()
	{
		var refreshToken = "test_refresh_token";
		var user = new User(
			id: "test_id",
			name: "Test User",
			email: "test@twoaxis.org",
			password: "",
			type: UserType.STAFF,
			tenantId: null,
			createdAt: DateTime.UtcNow,
			permissions: []
		);

		_mockRefreshRepo.Setup(r => r.GetToken(refreshToken))
					 .ReturnsAsync(new RefreshToken(refreshToken, "wrong_id", DateTime.Now));

		await Assert.ThrowsAsync<InvalidRefreshTokenException>(
			() => _authService.Logout("test_id", refreshToken, null));

		_mockRefreshRepo.Verify(r => r.GetToken(refreshToken), Times.Once);
		_mockRefreshRepo.Verify(r => r.DeleteToken(refreshToken), Times.Never);
		_mockFcmTokenRepo.Verify(r => r.DeleteToken(It.IsAny<string>()), Times.Never);
	}
	[Fact]
	public async Task Logout_SucceedWithoutFcmToken()
	{
		var refreshToken = "test_refresh_token";
		var user = new User(
			id: "test_id",
			name: "Test User",
			email: "test@twoaxis.org",
			password: "",
			type: UserType.STAFF,
			tenantId: null,
			createdAt: DateTime.UtcNow,
			permissions: []
		);

		_mockRefreshRepo.Setup(r => r.GetToken(refreshToken))
					 .ReturnsAsync(new RefreshToken(refreshToken, "test_id", DateTime.Now));

		await _authService.Logout("test_id", refreshToken, null);

		_mockRefreshRepo.Verify(r => r.GetToken(refreshToken), Times.Once);
		_mockRefreshRepo.Verify(r => r.DeleteToken(refreshToken), Times.Once);
		_mockFcmTokenRepo.Verify(r => r.DeleteToken(It.IsAny<string>()), Times.Never);
	}

	[Fact]
	public async Task Logout_SucceedWithFcmTokenNotFound()
	{
		var refreshToken = "test_refresh_token";
		var fcmToken = "test_fcm_token";

		var user = new User(
			id: "test_id",
			name: "Test User",
			email: "test@twoaxis.org",
			password: "",
			type: UserType.STAFF,
			tenantId: null,
			createdAt: DateTime.UtcNow,
			permissions: []
		);

		_mockRefreshRepo.Setup(r => r.GetToken(refreshToken))
					 .ReturnsAsync(new RefreshToken(refreshToken, "test_id", DateTime.Now));
		_mockFcmTokenRepo.Setup(r => r.GetToken(fcmToken))
					 .ReturnsAsync((FcmToken?) null);

		await _authService.Logout("test_id", refreshToken, fcmToken);

		_mockRefreshRepo.Verify(r => r.GetToken(refreshToken), Times.Once);
		_mockRefreshRepo.Verify(r => r.DeleteToken(refreshToken), Times.Once);
		_mockFcmTokenRepo.Verify(r => r.DeleteToken(It.IsAny<string>()), Times.Never);
	}


	[Fact]
	public async Task Logout_SucceedWithInvalidFcmToken()
	{
		var refreshToken = "test_refresh_token";
		var fcmToken = "test_fcm_token";

		var user = new User(
			id: "test_id",
			name: "Test User",
			email: "test@twoaxis.org",
			password: "",
			type: UserType.STAFF,
			tenantId: null,
			createdAt: DateTime.UtcNow,
			permissions: []
		);

		_mockRefreshRepo.Setup(r => r.GetToken(refreshToken))
					 .ReturnsAsync(new RefreshToken(refreshToken, "test_id", DateTime.Now));
		_mockFcmTokenRepo.Setup(r => r.GetToken(fcmToken))
					 .ReturnsAsync(new FcmToken("wrong_id", fcmToken));

		await _authService.Logout("test_id", refreshToken, fcmToken);

		_mockRefreshRepo.Verify(r => r.GetToken(refreshToken), Times.Once);
		_mockRefreshRepo.Verify(r => r.DeleteToken(refreshToken), Times.Once);
		_mockFcmTokenRepo.Verify(r => r.DeleteToken(It.IsAny<string>()), Times.Never);
	}

	[Fact]
	public async Task Logout_SucceedWithFcmToken()
	{
		var refreshToken = "test_refresh_token";
		var fcmToken = "test_fcm_token";

		var user = new User(
			id: "test_id",
			name: "Test User",
			email: "test@twoaxis.org",
			password: "",
			type: UserType.STAFF,
			tenantId: null,
			createdAt: DateTime.UtcNow,
			permissions: []
		);

		_mockRefreshRepo.Setup(r => r.GetToken(refreshToken))
					 .ReturnsAsync(new RefreshToken(refreshToken, "test_id", DateTime.Now));
		_mockFcmTokenRepo.Setup(r => r.GetToken(fcmToken))
					 .ReturnsAsync(new FcmToken("test_id", fcmToken));

		await _authService.Logout("test_id", refreshToken, fcmToken);

		_mockRefreshRepo.Verify(r => r.GetToken(refreshToken), Times.Once);
		_mockRefreshRepo.Verify(r => r.DeleteToken(refreshToken), Times.Once);
		_mockFcmTokenRepo.Verify(r => r.DeleteToken(fcmToken), Times.Once);
	}

	[Fact]
	public async Task VerifyPasswordReset_ShouldThrowResetPasswordVerifyException_WhenTokenNotFound()
	{
		var email = "test@twoaxis.org";
		var user = new User("test_id", "Test User", email, "hashed", UserType.STAFF, null, DateTime.UtcNow, []);
		_mockUserRepo.Setup(r => r.GetUserByEmail(email)).ReturnsAsync(user);
		_mockPasswordResetTokenRepo.Setup(r => r.GetLatestByUserId(user.Id)).ReturnsAsync((PasswordResetToken?)null);

		await Assert.ThrowsAsync<ResetPasswordVerifyException>(() => _authService.VerifyPasswordReset(email, "123456"));
	}

	[Fact]
	public async Task VerifyPasswordReset_ShouldThrowResetPasswordVerifyException_WhenTokenExpired()
	{
		var email = "test@twoaxis.org";
		var user = new User("test_id", "Test User", email, "hashed", UserType.STAFF, null, DateTime.UtcNow, []);
		var token = new PasswordResetToken { Id = "token_id", Code = "123456", UserId = user.Id, ExpiredAt = DateTime.UtcNow.AddMinutes(-1) };
		_mockUserRepo.Setup(r => r.GetUserByEmail(email)).ReturnsAsync(user);
		_mockPasswordResetTokenRepo.Setup(r => r.GetLatestByUserId(user.Id)).ReturnsAsync(token);

		await Assert.ThrowsAsync<ResetPasswordVerifyException>(() => _authService.VerifyPasswordReset(email, "123456"));
	}

	[Fact]
	public async Task VerifyPasswordReset_ShouldThrowResetPasswordVerifyException_WhenCodeIsIncorrect()
	{
		var email = "test@twoaxis.org";
		var user = new User("test_id", "Test User", email, "hashed", UserType.STAFF, null, DateTime.UtcNow, []);
		var token = new PasswordResetToken { Id = "token_id", Code = "123456", UserId = user.Id, ExpiredAt = DateTime.UtcNow.AddMinutes(10) };
		_mockUserRepo.Setup(r => r.GetUserByEmail(email)).ReturnsAsync(user);
		_mockPasswordResetTokenRepo.Setup(r => r.GetLatestByUserId(user.Id)).ReturnsAsync(token);

		await Assert.ThrowsAsync<ResetPasswordVerifyException>(() => _authService.VerifyPasswordReset(email, "wrong_code"));
	}

	[Fact]
	public async Task SubmitPasswordReset_ShouldThrowSubmitNewPasswordException_WhenVerificationFails()
	{
		var email = "test@twoaxis.org";
		var user = new User("test_id", "Test User", email, "hashed", UserType.STAFF, null, DateTime.UtcNow, []);
		_mockUserRepo.Setup(r => r.GetUserByEmail(email)).ReturnsAsync(user);
		_mockPasswordResetTokenRepo.Setup(r => r.GetLatestByUserId(user.Id)).ReturnsAsync((PasswordResetToken?)null);

		await Assert.ThrowsAsync<SubmitNewPasswordException>(() => _authService.SubmitPasswordReset(email, "123456", "new_password"));
	}

	[Fact]
	public async Task VerifyPasswordReset_ShouldThrowUserNotFoundException_WhenUserNotFound()
	{
		var email = "nonexistent@twoaxis.org";
		_mockUserRepo.Setup(r => r.GetUserByEmail(email)).ReturnsAsync((User?)null);

		await Assert.ThrowsAsync<UserNotFoundException>(() => _authService.VerifyPasswordReset(email, "123456"));
	}

	[Fact]
	public async Task SubmitPasswordReset_ShouldThrowUserNotFoundException_WhenUserNotFound()
	{
		var email = "nonexistent@twoaxis.org";
		_mockUserRepo.Setup(r => r.GetUserByEmail(email)).ReturnsAsync((User?)null);

		await Assert.ThrowsAsync<UserNotFoundException>(() => _authService.SubmitPasswordReset(email, "123456", "password"));
	}
}
