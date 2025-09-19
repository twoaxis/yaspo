using Application.DTOs.Tenant;
using Application.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;

namespace Api.Controllers;

[Route("tenant")]
[ApiController]
public class TenantController(TenantService tenantService) : ControllerBase
{

	public readonly TenantService _tenantService = tenantService;


	[Authorize(Policy = "RequireStaff")]
	[HttpPut("single")]
	public async Task<IActionResult> CreateSingleClass([FromBody] SingleClassCreationDTO request)
	{


		var tenantClaim = User.FindFirst("tenant")?.Value;
		if (!string.IsNullOrEmpty(tenantClaim) && tenantClaim.Trim() != "{}")  

		return Forbid();

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		await _tenantService.CreateSingleClassTenant(User.FindFirst(ClaimTypes.NameIdentifier)?.Value!, request.Name, request.Plan);

		return Ok();

	}
}
