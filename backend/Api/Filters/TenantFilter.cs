using Application.DTOs.Tenant;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace Api.Filters;
public class TenantFilter : IAsyncActionFilter
{
	public async Task OnActionExecutionAsync(ActionExecutingContext context, ActionExecutionDelegate next)
	{
		var tenantClaim = context.HttpContext.User.FindFirst("tenant")?.Value;

		if (string.IsNullOrWhiteSpace(tenantClaim) || tenantClaim.Trim() == "{}")
		{
			context.Result = new ForbidResult();
			return;
		}

		var tenant = JsonSerializer.Deserialize<TokenTenantDTO>(
			tenantClaim,
			new JsonSerializerOptions
			{
				PropertyNameCaseInsensitive = true,
				Converters = { new JsonStringEnumConverter() }
			}
		);

		context.HttpContext.Items["Tenant"] = tenant!;

		await next();
	}
}
