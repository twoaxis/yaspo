using Microsoft.AspNetCore.Authorization;
using System.Linq;
using System.Security.Claims;
using System.Text.Json;

namespace Api.Authorization;

public class PermissionHandler : AuthorizationHandler<PermissionRequirement>
{
	protected override Task HandleRequirementAsync(AuthorizationHandlerContext context, PermissionRequirement requirement)
	{
		var permissionsClaim = context.User.FindAll("permissions");

		if (permissionsClaim != null && permissionsClaim.Count() != 0)
		{
			try
			{
				if (permissionsClaim.Select(p => p.Value).Contains(requirement.Type.ToString()))
				{
					context.Succeed(requirement);
				}
			}
			catch(Exception ex)
			{
				Console.WriteLine($"Failed to parse permissions claim: {ex.Message}");
			}
		}
		return Task.CompletedTask;
	}
}
