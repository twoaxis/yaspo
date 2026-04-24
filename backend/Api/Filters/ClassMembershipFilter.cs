using Application.DTOs.Tenant;
using Domain.Enums;
using Domain.Interfaces;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;
using System.Security.Claims;

namespace Api.Filters;

public class ClassMembershipFilter(IUserRepository userRepository, IClassRepository classRepository) : IAsyncActionFilter
{
	private readonly IUserRepository _userRepository = userRepository;
	private readonly IClassRepository _classRepository = classRepository;

	public async Task OnActionExecutionAsync(ActionExecutingContext context, ActionExecutionDelegate next)
	{
		var userId = context.HttpContext.User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
		var tenant = context.HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (userId == null || tenant == null)
		{
			context.Result = new ForbidResult();
			return;
		}

		if (!context.RouteData.Values.TryGetValue("classId", out var classIdValue) || classIdValue is not string classId)
		{
			await next();
			return;
		}

		string resolvedClassId = classId;
		if (classId == "single")
		{
			var classes = await _classRepository.GetAllClassesByTenantId(tenant.Id);
			if (tenant.Type == TenantType.SINGLE_CLASS && classes.Count > 0)
			{
				resolvedClassId = classes[0].Id;
			}
			else
			{
				context.Result = new NotFoundResult();
				return;
			}
		}

		var permissions = context.HttpContext.User.FindAll("permissions").Select(p => p.Value).ToList();
		var hasManagerPermission = permissions.Contains(PermissionType.MANAGE_CLASSES.ToString()) ||
		                           permissions.Contains(PermissionType.MANAGE_STUDENTS.ToString()) ||
		                           permissions.Contains(PermissionType.MANAGE_STAFF.ToString());

		if (!hasManagerPermission)
		{
			var isInClass = await _userRepository.IsUserInClass(userId, resolvedClassId);

			if (!isInClass)
			{
				context.Result = new ForbidResult();
				return;
			}
		}

		await next();
	}
}
