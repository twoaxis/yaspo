using Application.DTOs.User;
using Domain.Interfaces;
using Domain.Exceptions;

namespace Application.Tests.Services;

public class UserService (IUserRepository userRepository)
{
	private readonly IUserRepository _userRepository = userRepository;

    public async Task<UserProfileDTO> GetUserProfile(string tenantId, string userId)
    {
        var user = await _userRepository.GetUserById(userId) ?? throw new UserNotFoundException();

        if (user.TenantId != tenantId) throw new InvalidTenantException();

        return new UserProfileDTO
        {
            Name = user.Name,
            Type = user.Type.ToString(),
			Email = user.Email
		};
    }

	public async Task UpdateName(string userId, string name)
	{
		await _userRepository.SetUserName(userId, name);
	}
}
