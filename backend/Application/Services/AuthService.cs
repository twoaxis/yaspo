
using Application.DTOs.Auth;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;
using System.Security.Cryptography;

namespace Application.Services;

public class AuthService(IUserRepository userRepository, IRefreshTokenRepository refreshTokenRepository, IUserJwtProvider userJwtProvider)
{
	private readonly IUserRepository _userRepository = userRepository;
	private readonly IRefreshTokenRepository _refreshTokenRepository = refreshTokenRepository;
	private readonly IUserJwtProvider _userJwtProvider = userJwtProvider;

	public async Task<AuthResponseDTO> Signup(string name, string email, string password)
	{
		var existing = await _userRepository.GetUserByEmail(email);
		if (existing != null)
			throw new UserExistsException();


		var uuid = Guid.NewGuid().ToString();
		var refreshToken = Convert.ToBase64String(RandomNumberGenerator.GetBytes(64));
		var hashedPassword = BCrypt.Net.BCrypt.HashPassword(password, 10);

		await _userRepository.CreateUser(uuid, name, email, hashedPassword, UserType.STAFF, null);
		await _refreshTokenRepository.AddToken(refreshToken, uuid, DateTime.UtcNow.AddMonths(1));

		var token = _userJwtProvider.CreateToken(uuid, name, email, null, UserType.STAFF);

		return new AuthResponseDTO
		{
			AccessToken = token,
			RefreshToken = refreshToken,
		};
	}

	public async Task<AuthResponseDTO> Login(string email, string password)
	{
		var user = await _userRepository.GetUserByEmail(email);
		if (user == null)
			throw new InvalidCredentialsException();

		if(!BCrypt.Net.BCrypt.Verify(password, user.Password)) 
			throw new InvalidCredentialsException();


		var refreshToken = Convert.ToBase64String(RandomNumberGenerator.GetBytes(64));
		await _refreshTokenRepository.AddToken(refreshToken, user.Id, DateTime.UtcNow.AddMonths(1));

		var token = _userJwtProvider.CreateToken(user.Id, user.Name, email, user.Tenant, user.Type);

		return new AuthResponseDTO
		{
			AccessToken = token,
			RefreshToken = refreshToken,
		};
	}
	public async Task<AuthResponseDTO> Refresh(string refreshToken)
	{
		var token = await _refreshTokenRepository.GetToken(refreshToken);
		if (token == null)
			throw new InvalidRefreshTokenException();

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

		var acccessToken = _userJwtProvider.CreateToken(user.Id, user.Name, user.Email, user.Tenant, user.Type);

		return new AuthResponseDTO
		{
			AccessToken = acccessToken,
			RefreshToken = newRefreshToken,
		};


	}
}
