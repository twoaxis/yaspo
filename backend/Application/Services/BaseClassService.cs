using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;

namespace Application.Services;

public abstract class BaseClassService(IClassRepository classRepository, IUserRepository userRepository)
{
    protected readonly IClassRepository _classRepository = classRepository;
	protected readonly IUserRepository _userRepository = userRepository;

	protected async Task<string> ResolveClassId(string classId)
    {
        var classes = await _classRepository.GetAllClasses();

        if (classId == "single")
        {
            if (classes.Count > 0)
            {
                return classes[0].Id;
            }
            throw new InvalidClassException();
        }

        if (!classes.Any(c => c.Id == classId))
        {
            throw new InvalidClassException();
        }

        return classId;
    }

	protected async Task<string> ResolveClassIdForUser(string classId, string userId)
	{
		var resolvedClassId = await ResolveClassId(classId);
		var user = await _userRepository.GetUserById(userId) ?? throw new UserNotFoundException();

		if(!user.Classes.Any(c => c.Id == resolvedClassId))
		{
			throw new InvalidClassException();
		}

		return resolvedClassId;
	}
}
