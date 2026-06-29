using Application.DTOs.User;
using Domain.Interfaces;
using Domain.Exceptions;

namespace Application.Services;

public class UserService (IUserRepository userRepository)
{
	private readonly IUserRepository _userRepository = userRepository;

    public async Task<UserProfileDTO> GetUserProfile(string userId)
    {
        var user = await _userRepository.GetUserById(userId) ?? throw new UserNotFoundException();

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

	public async Task<List<UserClassDTO>> GetUserClasses(string userId)
	{
		var user = await _userRepository.GetUserById(userId) ?? throw new UserNotFoundException();

		return user.Classes.Select(c => new UserClassDTO
		{
			Id = c.Id,
			Name = c.Name
		}).ToList();
	}
}
