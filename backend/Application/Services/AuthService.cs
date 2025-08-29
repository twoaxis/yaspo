
using Domain.Enums;
using Domain.Interfaces;
using Domain.Exceptions;

namespace Application.Services;

public class AuthService(IUserRepository userRepository, IUserJwtProvider userJwtProvider)
{
    private readonly IUserRepository _userRepository = userRepository;
    private readonly IUserJwtProvider _userJwtProvider = userJwtProvider;

    public async Task<string> Signup(string name, string email, string password)
    {
		var existing = await _userRepository.GetUserByEmail(email);
		if (existing != null)
			throw new UserExistsException();


		var uuid = Guid.NewGuid().ToString();
		await _userRepository.CreateUser(uuid, name, email, BCrypt.Net.BCrypt.HashPassword(password), UserType.STAFF, null);

        var token = _userJwtProvider.CreateToken(uuid, name, email, null, UserType.STAFF);

        return token.ToString();
    }
}
