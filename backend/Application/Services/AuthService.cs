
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

		await _userRepository.CreateUser(uuid, name, email, BCrypt.Net.BCrypt.HashPassword(password), UserType.STAFF, null);
		await _refreshTokenRepository.AddToken(refreshToken, uuid, DateTime.UtcNow.AddMonths(1));

		var token = _userJwtProvider.CreateToken(uuid, name, email, null, UserType.STAFF);

		return new AuthResponseDTO
		{
			AccessToken = token,
			RefreshToken = refreshToken,
		};
	}
}
