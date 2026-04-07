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
            if (tenant.Type == TenantType.SINGLE_CLASS)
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

    protected async Task ValidateUserInClass(string userId, UserType userType, string classId)
    {
        var user = await _userRepository.GetUserById(userId) ?? throw new UserNotFoundException();

        if (userType == UserType.STAFF)
        {
            var isEducator = user.Permissions.Any(p => p.Type == PermissionType.EDUCATOR);
            if (!isEducator)
            {
                // Non-educator staff do not have class constraints
                return;
            }
        }

        var isUserInClass = await _userRepository.IsUserInClass(userId, classId);
        if (!isUserInClass)
        {
            throw new UserNotInClassException();
        }
    }
}
