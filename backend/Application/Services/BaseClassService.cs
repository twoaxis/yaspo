using Application.DTOs.Tenant;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;

namespace Application.Services;

public abstract class BaseClassService(IClassRepository classRepository, IUserRepository userRepository)
{
    protected readonly IClassRepository _classRepository = classRepository;
	protected readonly IUserRepository _userRepository = userRepository;

	protected async Task<string> ResolveClassId(TokenTenantDTO tenant, string classId)
    {
        var classes = await _classRepository.GetAllClassesByTenantId(tenant.Id);

        if (classId == "single")
        {
            if (tenant.Type == TenantType.SINGLE_CLASS && classes.Count > 0)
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

	protected async Task<string> ResolveClassIdForUser(TokenTenantDTO tenant, string classId, string userId)
	{
		var resolvedClassId = await ResolveClassId(tenant, classId);
		var user = await _userRepository.GetUserById(userId) ?? throw new UserNotFoundException();

		if(user.Tenant == null || user.Tenant.Id != tenant.Id)
		{
			throw new InvalidTenantException();
		}

		if(!user.Classes.Any(c => c.Id == resolvedClassId))
		{
			throw new InvalidClassException();
		}

		return resolvedClassId;
	}
}
