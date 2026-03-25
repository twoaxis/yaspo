using Api.Filters;
using Application.DTOs.Tenant;
using Application.Services;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Authentication;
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

	[Authorize(Policy = "RequireStaff")]
	[HttpPut("organization")]
	public async Task<IActionResult> CreateOrganization([FromBody] OrganizationCreationDTO request)
	{
		var tenantClaim = User.FindFirst("tenant")?.Value;
		if (!string.IsNullOrEmpty(tenantClaim) && tenantClaim.Trim() != "{}")
			return Forbid();

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		await _tenantService.CreateOrganizationTenant(User.FindFirst(ClaimTypes.NameIdentifier)?.Value!, request.Name);

		return Ok();

	}

	[HttpDelete]
	[ServiceFilter(typeof(TenantFilter))]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireManageTenant")]
	public async Task<IActionResult> DeleteTenant([FromBody] TenantDeletionDTO request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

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

	[HttpPost]
	[ServiceFilter(typeof(TenantFilter))]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireManageTenant")]
	public async Task<IActionResult> UpdateTenant([FromBody] TenantUpdateDTO request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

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
