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

		if (request.Card == null || request.Card.CardNumber != "1234 1234 1234 1234" || request.Card.Expiry != "06/2026" || request.Card.Cvv != "123" || request.Card.CardholderName != "Mohamed Eldahtoury")
		{
			return BadRequest(new { message = "Payment declined" });
		}

		await _tenantService.CreateSingleClassTenant(User.FindFirst(ClaimTypes.NameIdentifier)?.Value!, request.Name, request.Plan, request.Card);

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

		if (request.Card == null || request.Card.CardNumber != "1234 1234 1234 1234" || request.Card.Expiry != "06/2026" || request.Card.Cvv != "123" || request.Card.CardholderName != "Mohamed Eldahtoury")
		{
			return BadRequest(new { message = "Payment declined" });
		}

		await _tenantService.CreateOrganizationTenant(User.FindFirst(ClaimTypes.NameIdentifier)?.Value!, request.Name, request.Plan, request.Card);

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

	[HttpGet("billing")]
	[ServiceFilter(typeof(TenantFilter))]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireManageTenant")]
	public async Task<IActionResult> GetBillingDetails()
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var details = await _tenantService.GetBillingDetails(tenant!.Id);
		return Ok(details);
	}

	[HttpPut("billing/card")]
	[ServiceFilter(typeof(TenantFilter))]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireManageTenant")]
	public async Task<IActionResult> UpdatePaymentCard([FromBody] PaymentCardDTO request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		if (request.CardNumber != "1234 1234 1234 1234" || request.Expiry != "06/2026" || request.Cvv != "123" || request.CardholderName != "Mohamed Eldahtoury")
		{
			return BadRequest(new { message = "Payment declined" });
		}

		await _tenantService.UpdatePaymentCard(tenant!.Id, request);
		return Ok();
	}

	[HttpPut("billing/plan")]
	[ServiceFilter(typeof(TenantFilter))]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireManageTenant")]
	public async Task<IActionResult> UpdatePlan([FromBody] UpdatePlanDTO request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		await _tenantService.UpdatePlan(tenant!.Id, request.Plan);
		return Ok();
	}

	[HttpPut("billing/cancel")]
	[ServiceFilter(typeof(TenantFilter))]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireManageTenant")]
	public async Task<IActionResult> CancelSubscription()
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		await _tenantService.CancelSubscription(tenant!.Id);
		return Ok();
	}
}
