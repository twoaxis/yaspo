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
public class TenantController(TenantService tenantService, BillingService billingService) : ControllerBase
{
	public readonly TenantService _tenantService = tenantService;
	public readonly BillingService _billingService = billingService;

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

		try
		{
			await _tenantService.CreateSingleClassTenant(
				User.FindFirst(ClaimTypes.NameIdentifier)?.Value!, 
				request.Name, 
				request.Plan,
				request.Payment.CardNumber,
				request.Payment.Expiry,
				request.Payment.Cvv,
				request.Payment.CardHolderName
			);

			return Ok();
		}
		catch (PaymentFailedException)
		{
			return BadRequest();
		}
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

		try
		{
			await _tenantService.CreateOrganizationTenant(
				User.FindFirst(ClaimTypes.NameIdentifier)?.Value!, 
				request.Name,
				request.Plan,
				request.Payment.CardNumber,
				request.Payment.Expiry,
				request.Payment.Cvv,
				request.Payment.CardHolderName
			);

			return Ok();
		}
		catch (PaymentFailedException)
		{
			return BadRequest();
		}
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
	[Authorize(Policy = "RequireManageBilling")]
	public async Task<IActionResult> GetBillingInfo()
	{
		var tenantToken = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var tenant = await _tenantService.GetTenantById(tenantToken!.Id);

		return Ok(new
		{
			plan = tenant?.Plan.ToString(),
			status = tenant?.SubscriptionStatus,
			nextBillingDate = tenant?.NextBillingDate,
			cardBrand = tenant?.CardBrand,
			last4 = tenant?.Last4,
			cardExpiry = tenant?.CardExpiry,
			cardHolderName = tenant?.CardHolderName
		});
	}

	[HttpPost("billing/card")]
	[ServiceFilter(typeof(TenantFilter))]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireManageBilling")]
	public async Task<IActionResult> UpdateCard([FromBody] PaymentDTO request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		
		try
		{
			await _billingService.UpdateCard(
				tenant!.Id, 
				User.FindFirst(ClaimTypes.NameIdentifier)?.Value!,
				request.CardNumber,
				request.Expiry,
				request.Cvv,
				request.CardHolderName
			);
			return Ok();
		}
		catch (PaymentFailedException)
		{
			return BadRequest();
		}
	}

	[HttpPost("billing/cancel")]
	[ServiceFilter(typeof(TenantFilter))]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireManageBilling")]
	public async Task<IActionResult> CancelSubscription()
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		await _billingService.CancelSubscription(tenant!.Id, User.FindFirst(ClaimTypes.NameIdentifier)?.Value!);
		return Ok();
	}

	[HttpPost("billing/plan")]
	[ServiceFilter(typeof(TenantFilter))]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireManageBilling")]
	public async Task<IActionResult> ChangePlan([FromBody] ChangePlanDTO request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		await _billingService.ChangePlan(tenant!.Id, User.FindFirst(ClaimTypes.NameIdentifier)?.Value!, request.Plan);
		return Ok();
	}
}
