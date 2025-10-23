using Application.DTOs.Announcements;
using Application.DTOs.Tenant;
using Application.Services;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace Api.Controllers;

[Route("announcements")]
[ApiController]
public class AnnouncementController(AnnouncementService announcementService) : ControllerBase
{
	public readonly AnnouncementService _announcementService = announcementService;

	[HttpPut]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> CreateSingleClassAnnouncement([FromBody] CreateAnnouncementDTO request)
	{
		var tenantClaim = User.FindFirst("tenant")?.Value;
		if (string.IsNullOrEmpty(tenantClaim) && tenantClaim!.Trim() == "{}") return Forbid();
		var tenant = JsonSerializer.Deserialize<TokenTenantDTO>(tenantClaim, new JsonSerializerOptions { PropertyNameCaseInsensitive = true, Converters = { new JsonStringEnumConverter() } });

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		var id = await _announcementService.CreateSingleClassAnnouncement(tenant!.Id, request.Content, User.FindFirst(ClaimTypes.NameIdentifier)?.Value!);

		return StatusCode(StatusCodes.Status201Created, new {
			id
		});
	}

	[HttpGet]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GetSingleClassAnnouncements()
	{
		var tenantClaim = User.FindFirst("tenant")?.Value;
		if (string.IsNullOrEmpty(tenantClaim) && tenantClaim!.Trim() == "{}") return Forbid();
		var tenant = JsonSerializer.Deserialize<TokenTenantDTO>(tenantClaim, new JsonSerializerOptions { PropertyNameCaseInsensitive = true, Converters = { new JsonStringEnumConverter() } });

		var announcements = await _announcementService.GetSingleClassAnnouncements(tenant!.Id);

		return Ok(announcements);
	}

	[HttpDelete("{id}")]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> DeleteAnnouncement([FromRoute] string id)
	{
		var tenantClaim = User.FindFirst("tenant")?.Value;
		if (string.IsNullOrEmpty(tenantClaim) && tenantClaim!.Trim() == "{}") return Forbid();
		var tenant = JsonSerializer.Deserialize<TokenTenantDTO>(tenantClaim, new JsonSerializerOptions { PropertyNameCaseInsensitive = true, Converters = { new JsonStringEnumConverter() } });

		try
		{
			await _announcementService.DeleteSingleClassAnnouncement(tenant!.Id, id);

			return NoContent();
		}
		catch(AnnouncementNotFoundException)
		{
			return NotFound();
		}
		catch(InvalidClassException)
		{
			return NotFound();
		}
	}
}
