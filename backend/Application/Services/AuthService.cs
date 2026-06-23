
using Application.DTOs.Auth;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;
using System.Security.Cryptography;

namespace Application.Services;

public class AuthService(
	IUserRepository userRepository,
	IRefreshTokenRepository refreshTokenRepository,
	IFcmTokenRepository fcmTokenRepository,
	IUserJwtProvider userJwtProvider,
	IPasswordResetTokenRepository passwordResetTokenRepository,
	IEmailVerificationTokenRepository emailVerificationTokenRepository,
	IEmailProvider emailProvider)
{
	private readonly IUserRepository _userRepository = userRepository;
	private readonly IRefreshTokenRepository _refreshTokenRepository = refreshTokenRepository;
	private readonly IFcmTokenRepository _fcmTokenRepository = fcmTokenRepository;
	private readonly IUserJwtProvider _userJwtProvider = userJwtProvider;
	private readonly IPasswordResetTokenRepository _passwordResetTokenRepository = passwordResetTokenRepository;
	private readonly IEmailVerificationTokenRepository _emailVerificationTokenRepository = emailVerificationTokenRepository;
	private readonly IEmailProvider _emailProvider = emailProvider;

	public async Task<AuthResponseDTO> Signup(string name, string email, string password, string? fcmToken)
	{
		var existing = await _userRepository.GetUserByEmail(email);
		if (existing != null)
		{
			if (existing.IsEmailVerified)
				throw new UserExistsException();
			else
				await _userRepository.DeleteUser(existing.Id);
		}

		var uuid = Guid.NewGuid().ToString();
		var hashedPassword = BCrypt.Net.BCrypt.HashPassword(password, 10);

		List<Permission> permissions =
		[
			new() { Type = PermissionType.MANAGE_SELF_PROFILE, UserId = uuid },
			new() { Type = PermissionType.MANAGE_STUDENTS, UserId = uuid },
			new() { Type = PermissionType.MANAGE_STAFF, UserId = uuid },
			new() { Type = PermissionType.MANAGE_BILLING, UserId = uuid },
			new() { Type = PermissionType.MANAGE_TENANT, UserId = uuid },
			new() { Type = PermissionType.MANAGE_CLASSES, UserId = uuid },
			new() { Type = PermissionType.EDUCATOR, UserId = uuid },
		];

		await _userRepository.CreateUser(uuid, name,email, hashedPassword, UserType.STAFF, null, DateTime.UtcNow, permissions);

		var otp = RandomNumberGenerator.GetInt32(100000, 999999).ToString();
		await _emailVerificationTokenRepository.CreateToken(Guid.NewGuid().ToString(), uuid, otp, DateTime.UtcNow.AddMinutes(10));
		_emailProvider.SendEmail(email, "Verify your email", $"Your OTP is {otp}");

		return new AuthResponseDTO
		{
			AccessToken = "",
			RefreshToken = "",
		};
	}

	public async Task<AuthResponseDTO> VerifySignup(string email, string otp, string? fcmToken)
	{
		var user = await _userRepository.GetUserByEmail(email) ?? throw new UserNotFoundException();

		if (user.IsEmailVerified)
			throw new InvalidTokenException();

		var token = await _emailVerificationTokenRepository.GetLatestByUserId(user.Id) ?? throw new InvalidTokenException();

		if (token.ExpiredAt <= DateTime.UtcNow)
			throw new InvalidCredentialsException();

		if (token.Code != otp)
			throw new InvalidTokenException();

		await _userRepository.SetEmailVerified(user.Id, true);
		await _emailVerificationTokenRepository.DeleteByUserId(user.Id);

		var refreshToken = Convert.ToBase64String(RandomNumberGenerator.GetBytes(64));
		await _refreshTokenRepository.AddToken(refreshToken, user.Id, DateTime.UtcNow.AddMonths(1));

		if (fcmToken != null) await _fcmTokenRepository.AddToken(user.Id, fcmToken);

		var jwt = _userJwtProvider.CreateToken(user.Id, user.Name, email, null, UserType.STAFF, user.Permissions);

		return new AuthResponseDTO
		{
			AccessToken = jwt,
			RefreshToken = refreshToken,
		};
	}

	public async Task<AuthResponseDTO> Login(string email, string password, string? fcmToken)
	{
		var user = await _userRepository.GetUserByEmail(email) ?? throw new InvalidCredentialsException();

		if (!BCrypt.Net.BCrypt.Verify(password, user.Password))
			throw new InvalidCredentialsException();

		if (!user.IsEmailVerified)
			throw new EmailNotVerifiedException();

		var refreshToken = Convert.ToBase64String(RandomNumberGenerator.GetBytes(64));
		await _refreshTokenRepository.AddToken(refreshToken, user.Id, DateTime.UtcNow.AddMonths(1));

		var token = _userJwtProvider.CreateToken(user.Id, user.Name, email, user.Tenant, user.Type, user.Permissions);
		if(fcmToken != null) await _fcmTokenRepository.AddToken(user.Id, fcmToken);   

		return new AuthResponseDTO
		{
			AccessToken = token,
			RefreshToken = refreshToken,
		};
	}
	public async Task<AuthResponseDTO> Refresh(string refreshToken)
	{
		var token = await _refreshTokenRepository.GetToken(refreshToken) ?? throw new InvalidRefreshTokenException();
		if (DateTime.UtcNow > token.ExpiresAt)
		{
			await _refreshTokenRepository.DeleteToken(refreshToken);
			throw new InvalidRefreshTokenException();
		}

		var user = await _userRepository.GetUserById(token.UserId);

		if (user == null)
		{
			await _refreshTokenRepository.DeleteToken(refreshToken);
			throw new InvalidRefreshTokenException();
		}

		var newRefreshToken = Convert.ToBase64String(RandomNumberGenerator.GetBytes(64));

		await _refreshTokenRepository.DeleteToken(refreshToken);
		await _refreshTokenRepository.AddToken(newRefreshToken, user.Id, DateTime.UtcNow.AddMonths(1));

		var acccessToken = _userJwtProvider.CreateToken(user.Id, user.Name, user.Email, user.Tenant, user.Type, user.Permissions);

		return new AuthResponseDTO
		{
			AccessToken = acccessToken,
			RefreshToken = newRefreshToken,
		};
	}
	public async Task Logout(string userId, string refreshToken, string? fcmToken)
	{
		var token = await _refreshTokenRepository.GetToken(refreshToken) ?? throw new InvalidRefreshTokenException();
		if (token.UserId != userId) 
			throw new InvalidRefreshTokenException();

		await _refreshTokenRepository.DeleteToken(refreshToken);

		if(fcmToken != null) 
		{
			var fcmTokenFromDb = await _fcmTokenRepository.GetToken(fcmToken);
			if (fcmTokenFromDb?.UserId == userId)
				await _fcmTokenRepository.DeleteToken(fcmToken);
		}
	}

	public async Task RequestPasswordReset(string email)
	{
		var user = await _userRepository.GetUserByEmail(email);

		if (user == null)
			return;

		var otp = RandomNumberGenerator.GetInt32(100000, 999999).ToString();

		await _passwordResetTokenRepository.DeleteByUserId(user.Id);

		await _passwordResetTokenRepository.ResetPassword(
			id: Guid.NewGuid().ToString(),
			userId: user.Id,
			code: otp,
			expiredAt: DateTime.UtcNow.AddMinutes(10)
		);

		_emailProvider.SendEmail(user.Email, "Reset Password", $"Your OTP is {otp}");
	}

	public async Task VerifyPasswordReset(string email, string otp)
	{
		var user = await _userRepository.GetUserByEmail(email) ?? throw new UserNotFoundException();

		var token = await _passwordResetTokenRepository.GetLatestByUserId(user.Id) ?? throw new InvalidTokenException();

		if (token.ExpiredAt <= DateTime.UtcNow)
			throw new InvalidCredentialsException();

		if (token.Code != otp)
			throw new InvalidTokenException();
	}

	public async Task SubmitPasswordReset(string email, string otp, string newPassword)
	{
		await VerifyPasswordReset(email, otp);

		var user = await _userRepository.GetUserByEmail(email) ?? throw new UserNotFoundException();

		var hashed = BCrypt.Net.BCrypt.HashPassword(newPassword);
		await _userRepository.SetUserPassword(user.Id, hashed);
	}
}
