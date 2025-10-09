using Application.DTOs.Tenant;
using Application.Services;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Authentication;
using System.Security.Claims;
using System.Text.Json;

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

	[HttpDelete]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireManageTenant")]
	public async Task<IActionResult> DeleteTenant([FromBody] TenantDeletionDTO request)
	{
		var tenantClaim = User.FindFirst("tenant")?.Value;
		if (string.IsNullOrEmpty(tenantClaim) && tenantClaim!.Trim() == "{}") return Forbid();

		var tenant = JsonSerializer.Deserialize<TokenTenantDTO>(tenantClaim);

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			await _tenantService.DeleteTenant(User.FindFirst(ClaimTypes.NameIdentifier)?.Value!, tenant!.Id, request.Password);

			return Ok();
		}
		catch(InvalidCredentialException)
		{
			return Unauthorized();
		}
		catch
		{
			return Forbid();
		}
	}

	[HttpPost()]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireManageTenant")]
	public async Task<IActionResult> UpdateTenant([FromBody] TenantUpdateDTO request)
	{
		var tenantClaim = User.FindFirst("tenant")?.Value;
		if (string.IsNullOrEmpty(tenantClaim) && tenantClaim!.Trim() == "{}") return Forbid();

		var tenant = JsonSerializer.Deserialize<TokenTenantDTO>(tenantClaim);

		if (!ModelState.IsValid) 
		{
			return BadRequest(ModelState);
		}

		try
		{
			await _tenantService.UpdateTenant(tenant!.Id, request.Name);

			return Ok();
		}
		catch(TenantNotFoundException)
		{
			return Forbid();
		}
	}
}
