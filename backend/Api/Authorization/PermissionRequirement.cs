using Domain.Enums;
using Microsoft.AspNetCore.Authorization;

namespace Api.Authorization;

public class PermissionRequirement(PermissionType type) : IAuthorizationRequirement
{
	public PermissionType Type { get; } = type;
}
