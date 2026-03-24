using Application.DTOs.Tenant;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;

namespace Application.Services;

public abstract class BaseClassService(IClassRepository classRepository)
{
    protected readonly IClassRepository _classRepository = classRepository;

    protected async Task<string> ResolveClassId(TokenTenantDTO tenant, string classId)
    {
        var classes = await _classRepository.GetAllClassesByTenantId(tenant.Id);

        if (classId == "single")
        {
            if (tenant.Type == TenantType.SINGLE_CLASS)
            {
                return classes[0].Id;
            }
            throw new InvalidClassException(); // Or another exception depending on what's appropriate
        }

        if (!classes.Any(c => c.Id == classId))
        {
            throw new InvalidClassException();
        }

        return classId;
    }
}
